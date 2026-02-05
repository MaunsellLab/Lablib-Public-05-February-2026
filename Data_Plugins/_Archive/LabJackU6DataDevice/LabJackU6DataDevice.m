//
// LabJackU6DataDevice.m
// Lablib
//
// Copyright 2017-2025. All rights reserved.
//

/* Detailed information about the low-level LabJack calls used here can be found at:
 
 https://labjack.com/support/datasheets/u3/low-level-function-reference/feedback
 
 The following are some notes about how a robust LLDataDevice might be made from the existing code.
 This was never done, because we moved over to using other hardware for this functionality.
 
 The starting place for this code was porting over the plugin from MWorks, which was converted to
 Obj-C and Lablib format.  The first pass for a working LLDataDevice will be to have a task plugin
 that communicates directly with the LLDataDevice, as with the SDRDigitalOut.h digital output device
 in SignalDetection3.  This will closely follow the model used in the MWorks plugin regarding commands
 and data. Even in this version, setDataDevice: method calls will be made and serviced, but that will
 do little more than reset variables and ensure the device is ready.
 
 Once that version is up and running, it should be possible to extend the behavior of the device to allow
 for it to service the conventional data stream -- setting sampling intervals, number of active channels,
 etc.  Initially that will only need to be for DIO, but AIO should be a relatively simple extension in the
 future.
 
 Once the DIO is working OK, it should be relatively straightforward to have setDataEnabled: to start
 periodic sampling (or streaming) of digital values, and converting those samples into timestamps. Certainly
 that could be done with periodic sampling at whatever frequency the USB can support (200-1k Hz?), eventually
 it might be possible to stream, although I don't know how the streaming will interact with asynchronous 
 digital output that will be needed. */

#import <Lablib/LLPluginController.h>
#import <Lablib/LLSystemUtil.h>
#import "LabJackU6DataDevice.h"
#import "LabJackU6Settings.h"
#import "u6.h"
#include <dlfcn.h>

// From libusb.h
#define kBufferLength       2048
#define kDebounceS          0.005
#define kMaxAllowedTimeS    0.005
#define kUpdatePeriodUS     15000

// Digital output: Use a 12-bit word; EIO0-7, CIO0-2, convenience coding as follows:

#define LJU6_REWARD_FIO         0
#define LJU6_LEVER1_FIO         1
#define LJU6_LEVER1SOLENOID_FIO 2
#define LJU6_LASERTRIGGER_FIO   3
#define LJU6_LEVER2_FIO         4
#define LJU6_LEVER2SOLENOID_FIO 5
#define LJU6_COUNTER_FIO        6
#define LJU6_STROBE_FIO         7           // Strobe bit for digital output on EIO and CIO

typedef struct libusb_device_handle libusb_device_handle;

extern int libusb_reset_device(libusb_device_handle *dev);

static const char ljPortDir[3] = {                          // 0 input, 1 output
      (char)((0x01 << LJU6_REWARD_FIO)
           | (0x01 << LJU6_LEVER1SOLENOID_FIO)
           | (0x01 << LJU6_LEVER2SOLENOID_FIO)
           | (0x01 << LJU6_LASERTRIGGER_FIO)
           | (0x00 << LJU6_LEVER1_FIO)
           | (0x00 << LJU6_LEVER2_FIO)
           | (0x01 << LJU6_STROBE_FIO)),
    (char)0xff,                                             // EIO
    (char)0x0f};                                            // CIO

@implementation LabJackU6DataDevice

BOOL firstTrialSample;
long ELTrialStartTimeMS;

- (void)configure;
{
    LabJackU6Settings *settings;
    
    if ((settings = [[LabJackU6Settings alloc] init]) != nil) {
        [settings runPanel];
     }
    [self saveConfiguration];
}

- (void)dealloc;
{
    doingDealloc = YES;
    
//FIXME: must put these nodes back in and change them to proper scheduling
//FIXME: Couldn't we just close all the DO ports?
//    if (pulseScheduleNode != NULL) {        //shared_ptr so this tells us if it points to anything
//        [pulseScheduleNodeLock lock];
//        [pulseScheduleNode cancel];
//        [pulseScheduleNode reset];          // free the shared_ptr
//        [pulseScheduleNodeLock unlock];
//    }
    [self ljU6WriteDO:LJU6_REWARD_FIO state:0];      // close juice solenoid
// if (pollScheduleNode != NULL) {
//        [pollScheduleNodeLock lock];
//        [pollScheduleNode cancel];
//        [pollScheduleNode reset]; // drop shared_ptr
//        usleep(LJU6_DITASK_UPDATE_PERIOD_US * 2);  // wait for the last ones to finish
//        [pollScheduleNodeLock unlock];
//    }
    if (ljHandle == NULL) {
        return;
    }
    [deviceLock lock];
    closeUSBConnection(ljHandle);
    usleep(10000);                              // wait 10 ms for it to go down
    ljHandle = NULL;
    [deviceLock unlock];
}

- (void)debounceState:(BOOL *)thisState lastState:(BOOL *)lastState lastTimeS:(double *)lastTransitionTimeS;
{
    double timeNowS;
    
    if (*lastTransitionTimeS == 0) {                    // first call, count current state as valid
        *lastState = *thisState;
        *lastTransitionTimeS = [LLSystemUtil getTimeS];
    }
    else if (*thisState != *lastState) {
        timeNowS = [LLSystemUtil getTimeS];
        if (timeNowS - *lastTransitionTimeS < kDebounceS) {
            *thisState = *lastState;                    // discard changes during deadtime
        }
        else {
            *lastState = *thisState;                    // record and report the transition
            *lastTransitionTimeS = timeNowS;
        }
    }
}

- (unsigned long)digitalInputBits;
{
    uint8 sendDataBuff[1], recDataBuff[3], errorCode, errorFrame;
    long result;
    
    if (ljHandle == NULL) {
        return 0;
    }
    sendDataBuff[0] = 26;           // PortStateRead command
    
    [deviceLock lock];
    result = ehFeedback(ljHandle, sendDataBuff, sizeof(sendDataBuff), &errorCode, &errorFrame, recDataBuff,
                        sizeof(recDataBuff));
    [deviceLock unlock];
    if (result < 0) {
        NSLog(@"ehFeedback error, see stdout");     // note we will get a more informative error on stdout
        return 0;
    }
    if (errorCode) {
        NSLog(@"%@", [NSString stringWithFormat:@"ehFeedback: error with command, errorcode was %d", errorCode]);
        return 0;
    }
    return recDataBuff[0] | (recDataBuff[1] << 8);
}

- (void)digitalOutputBits:(unsigned long)bits;
{
    uint8 errorCode, errorFrame, sendDataBuff[18];
    long result;
    
    if (ljHandle == NULL) {
        return;
    }
    sendDataBuff[0] = 27;           // PortStateWrite, 7 bytes for this command -- load the word
    sendDataBuff[1] = 0xff;         // FIO: update
    sendDataBuff[2] = 0xff;         // EIO: update
    sendDataBuff[3] = 0x00;         // CIO: do not update
    sendDataBuff[4] = bits & 0x00ff;            // FIO: data
    sendDataBuff[5] = (bits & 0xff00) >> 8;     // EIO: data
    sendDataBuff[6] = 00;                       // CIO: data
    
    sendDataBuff[7] = 5;            // WaitShort, 2 bytes for this command
    sendDataBuff[8] = 1;            // Time (128 us steps)

    sendDataBuff[9] = 29;           // PortDirWrite - for some reason the above seems to reset the FIO input/output state
    sendDataBuff[10] = 0xff;        // FIO: update
    sendDataBuff[11] = 0xff;        // EIO: update
    sendDataBuff[12] = 0xff;        // CIO: update
    sendDataBuff[13] = ljPortDir[0];// FIO hardcoded above
    sendDataBuff[14] = ljPortDir[1];// EIO hardcoded above
    sendDataBuff[15] = ljPortDir[2];// CIO hardcoded above
    
    sendDataBuff[16] = 5;           // WaitShort   // 130424: w/o this 2 near-simul enc may result in 1st strobe still hi
    sendDataBuff[17] = 1;           // Time (128 us steps)

    [deviceLock lock];
    result = ehFeedback(ljHandle, sendDataBuff, sizeof(sendDataBuff), &errorCode, &errorFrame, NULL, 0);
    [deviceLock unlock];
    if (result < 0) {
        NSLog(@"ehFeedback error, see stdout");     // note we will get a more informative error on stdout
        return;
    }
    if (errorCode) {
        NSLog(@"%@", [NSString stringWithFormat:@"ehFeedback: error with command, errorcode was %d", errorCode]);
        return;
    }
    digitalOutputBits = bits;
}

- (void)digitalOutputBitsOff:(unsigned long)bits;
{
    [self digitalOutputBits:(digitalOutputBits & ~bits)];
}

- (void)digitalOutputBitsOn:(unsigned long)bits;
{
    [self digitalOutputBits:(digitalOutputBits | bits)];
}

- (void)disableData;
{
    if (ljHandle == NULL) {
        return;
    }
    if (self.dataEnabled) {                  // toggle from ON to OFF
        shouldKillPolling = YES;
        while (pollThread != nil) {
            usleep(100);
        }
        values.cumulativeTimeMS = ([LLSystemUtil getTimeS] - monitorStartTimeS) * 1000.0;
        lastReadDataTimeS = 0;
        values.sequences = 1;
        [monitor sequenceValues:values];
        self.deviceEnabled = NO;
        self.dataEnabled = NO;
    }
}

- (void)enableData;
{
    if (ljHandle == NULL) {
        return;
    }
    if (!self.dataEnabled) {                        // toggle from OFF to ON
        [self setupU6PortsAndRestartIfDead];                        // check on hardware, restart if needed.
        [deviceLock lock];
        if (pollThread == nil) {
            shouldKillPolling = NO;
            [NSThread detachNewThreadSelector:@selector(pollSamples) toTarget:self withObject:nil];
        }
        self.deviceEnabled = YES;
        self.dataEnabled = YES;
        [deviceLock unlock];
    }
}


- (instancetype)init;
{
    if (!dlopen_preflight("/usr/local/lib/liblabjackusb.dylib")) {
        NSLog(@"LabJackU6DataDevice: /usr/local/lib/liblabjackusb.dylib not found");
        return nil;
    }
    if ((self = [super init]) != nil) {
        digitalOutputBits = 0;
        pollThread = nil;
        LabJackU6SamplePeriodS = 0.002;
            
        dataLock = [[NSLock alloc] init];
        deviceLock = [[NSLock alloc] init];
        AIData = [[NSMutableArray alloc] init];
        ljHandle = (void *)openUSBConnection(-1);                           // Open first available U6 on USB
        if (ljHandle == NULL) {
            NSLog(@"LabJackU6DataDevice init: Found no LabJackU6");
            self.devicePresent = NO;
            return self;
        }
        NSLog(@"LabJackU6 Data Device initialized");
        self.devicePresent = YES;
        monitor = [[LabJackU6Monitor alloc] initWithID:@"LabJackU6" description:@"LabJackU6 Monitor"];

        [self setupU6PortsAndRestartIfDead];
        lever1Solenoid = lever2Solenoid = 0;
        if (![self ljU6WriteDO:LJU6_LEVER1SOLENOID_FIO state:lever1Solenoid]) {
            return self;
        }
        if (![self ljU6WriteDO:LJU6_LEVER2SOLENOID_FIO state:lever2Solenoid]) {
            return self;
        }
        pulseOn = pulseDuration = laserTrigger = strobedDigitalWord = 0;
        if (![self ljU6WriteDO:LJU6_REWARD_FIO state:pulseOn]) {
            return self;
        }
        if (![self ljU6WriteDO:LJU6_LASERTRIGGER_FIO state:laserTrigger]) {
            return self;
        }
        if (![self ljU6WriteDO:LJU6_STROBE_FIO state:strobedDigitalWord]) {
            return self;
        }
    }
    return self;
}

- (void)laserDO:(BOOL)state;
{
    [deviceLock lock];
    if ([self ljU6WriteDO:LJU6_LASERTRIGGER_FIO state:state] != YES) {
        NSLog(@"%@", [NSString stringWithFormat:@"writing laser trigger (state %d)", state]);
    }
    [deviceLock unlock];
}

- (void)leverSolenoidDO:(BOOL)state channel:(long)channel;
{
    [deviceLock lock];
    if ([self ljU6WriteDO:channel state:state] != YES) {
        NSLog(@"%@", [NSString stringWithFormat:
                      @"writing lever 1 solenoid state; device likely to be broken (state %d)", state]);
    }
    [deviceLock unlock];
}

- (void)strobedDigitalWordDO:(unsigned int)digWord;
{
    [self digitalOutputBits:digWord];
}

// Configure LabJack ports.  Callers must lock

- (BOOL)ljU6ConfigPorts;
{
    uint8 sendDataBuff[7], errorCode, errorFrame;
    long error;
    long aEnableTimers[] = {0, 0, 0, 0};                // configure timers (none)
    long aTimerModes[] = {0, 0, 0, 0};
    double aTimerValues[] = {0.0, 0.0, 0.0, 0.0};
    long aEnableCounters[] = {0, 1};                    // use Counter1
   
    if (ljHandle == NULL) {
        return NO;
    }
    
    // Setup FIO as constants specify; EIO always output; CIO mask is hardcoded
    
    sendDataBuff[0] = 29;       // PortDirWrite
    sendDataBuff[1] = 0xff;     // update mask for FIO: update all
    sendDataBuff[2] = 0xff;     // update mask for EIO
    sendDataBuff[3] = 0x0f;     // update mask for CIO (only 4 bits)
    sendDataBuff[4] = ljPortDir[0];
    sendDataBuff[5] = ljPortDir[1];
    sendDataBuff[6] = ljPortDir[2];
    
    if (ehFeedback(ljHandle, sendDataBuff, 7, &errorCode, &errorFrame, NULL, 0) < 0) {
        NSLog(@"bug: ehFeedback error, see stdout");
        return NO;
    }
    if (errorCode) {
        NSLog(@"%@", [NSString stringWithFormat:@"ehFeedback: error with command, errorCode was %d", errorCode]);
        return NO;
    }
    if ((error = eTCConfig(ljHandle, aEnableTimers, aEnableCounters, LJU6_COUNTER_FIO, LJ_tc48MHZ, 0, aTimerModes,
                               aTimerValues, 0, 0)) != 0) {
        NSLog(@"%@", [NSString stringWithFormat:@"eTCConfig failed, error code was %ld", error]);
        return NO;
    }
    return YES;
}

- (long)ljU6ReadPorts:(unsigned int *)fioState EIOState:(unsigned int *)eioState CIOState:(unsigned int *)cioState;
{
    uint8 sendDataBuff[3], recDataBuff[7];
    uint8 errorCode, errorFrame;
    
    sendDataBuff[0] = 26;       //IOType is PortStateRead
    sendDataBuff[1] = 55;       //IOType is Counter1
    sendDataBuff[2] = 0;        // - Don't reset counter
    
    if (ehFeedback(ljHandle, sendDataBuff, 3, &errorCode, &errorFrame, recDataBuff, 7) < 0)
        return -1L;
    if (errorCode) {
        return (long)errorCode;
    }
    *fioState = recDataBuff[0];
    *eioState = recDataBuff[1];
    *cioState = recDataBuff[2];
    
    // Unpack counter value
    uint32 counterValue;
    for (size_t i = 0; i < 4; i++) {
        ((uint8 *)(&counterValue))[i] = recDataBuff[3 + i];
    }
    counterValue = CFSwapInt32LittleToHost(counterValue);  // Convert to host byte order
    return 0L;
}

- (BOOL)ljU6WriteDO:(long)channel state:(long)state;
{
    uint8 sendDataBuff[2], errorCode, errorFrame;
    long result;
    
    if (ljHandle == NULL) {
        return NO;
    }
    sendDataBuff[0] = 11;                                     // IOType is BitStateWrite
    sendDataBuff[1] = channel + 128 * ((state > 0) ? 1 : 0);  // IONumber(bits 0-4) + State (bit 7)
    [deviceLock lock];
    result = ehFeedback(ljHandle, sendDataBuff, 2, &errorCode, &errorFrame, NULL, 0);
    [deviceLock unlock];
    if (result < 0) {
        NSLog(@"ljU6WriteDO: ehFeedback error, see stdout");
        return NO;
    }
    if (errorCode) {
        NSLog(@"%@", [NSString stringWithFormat:@"ljU6WriteDO: error with command, errorcode was %d", errorCode]);
        return NO;
    }
    return YES;
}

- (BOOL)ljU6WriteStrobedWord:(unsigned long)inWord;
{
    uint8 sendDataBuff[29];
    uint8 outEioBits = inWord & 0xff;
    uint8 outCioBits = (inWord & 0xf00) >> 8;
    uint8 errorCode, errorFrame;
    
    if (inWord > 0xfff) {
        NSLog(@"error writing strobed word; value is larger than 12 bits (ignored)");
        return NO;
    }
    sendDataBuff[0] = 27;           // PortStateWrite, 7 bytes for this command -- load the word
    sendDataBuff[1] = 0x00;         // FIO: don't update
    sendDataBuff[2] = 0xff;         // EIO: update
    sendDataBuff[3] = 0x0f;         // CIO: update
    sendDataBuff[4] = 0x00;         // FIO: data
    sendDataBuff[5] = outEioBits;   // EIO: data
    sendDataBuff[6] = outCioBits;   // CIO: data
    
    sendDataBuff[7] = 5;            // WaitShort, 2 bytes for this command
    sendDataBuff[8] = 1;            // Time (128 us steps)
    
    sendDataBuff[9]  = 11;          // BitStateWrite, 2 bytes for this command -- stobe data ready
    sendDataBuff[10] = 7 | 0x80;    // first 4 bits: port # (FIO7); last bit, state
    
    sendDataBuff[11] = 5;           // WaitShort, 2 bytes for this command
    sendDataBuff[12] = 1;           // Time (128 us steps)
    
    sendDataBuff[13] = 27;          // PortStateWrite, 7 bytes for this command -- clear word and strobe
    sendDataBuff[14] = 0x80;        // FIO: update pin 7: 0x80
    sendDataBuff[15] = 0xff;        // EIO: update
    sendDataBuff[16] = 0x0f;        // CIO: update
    sendDataBuff[17] = 0x00;        // FIO: data
    sendDataBuff[18] = 0x00;        // EIO: data
    sendDataBuff[19] = 0x00;        // CIO: data
    
    // Note: fixed the ljPortDir mask for CIO.  This may remove the need for the following code.
    // But needs testing before removal, and only slows us down by 128us

    sendDataBuff[20] = 29;          // PortDirWrite - for some reason the above seems to reset the FIO input/output state
    sendDataBuff[21] = 0xff;        // FIO: update
    sendDataBuff[22] = 0xff;        // EIO: update
    sendDataBuff[23] = 0xff;        // CIO: update
    sendDataBuff[24] = ljPortDir[0];// FIO hardcoded above
    sendDataBuff[25] = ljPortDir[1];// EIO hardcoded above
    sendDataBuff[26] = ljPortDir[2];// CIO hardcoded above
    
    sendDataBuff[27] = 5;           // WaitShort   // 130424: w/o this 2 near-simul enc may result in 1st strobe still hi
    sendDataBuff[28] = 1;           // Time (128 us steps)
    
    
    if (ehFeedback(ljHandle, sendDataBuff, sizeof(sendDataBuff), &errorCode, &errorFrame, NULL, 0) < 0) {
        NSLog(@"ehFeedback error, see stdout");     // note we will get a more informative error on stdout
        return NO;
    }
    if (errorCode) {
        NSLog(@"%@", [NSString stringWithFormat:@"ehFeedback: error with command, errorcode was %d", errorCode]);
        return NO;
    }
    return YES;
}

- (id <LLMonitor>)monitor;
{
    return monitor;
}

- (NSString *)name;
{
    return @"LabJackU6";
}

- (BOOL)readLeverDI:(BOOL *)outLever1 lever2:(BOOL *)outLever2;
{
    BOOL lever1State, lever2State;
    long result;
    unsigned int fioState = 0L;
    unsigned int eioState = 0L;
    unsigned int cioState = 0L;
    
    static BOOL lastLever1State = NO;
    static BOOL lastLever2State = NO;
    static long unsigned slowCount = 0;
    static long unsigned allCount = 0;
    static double lastLever1TransitionTimeS = 0;
    static double lastLever2TransitionTimeS = 0;
    
    double elapsedTimeS, startTimeS, slowPercent;
    
    [deviceLock lock];
    startTimeS = [LLSystemUtil getTimeS];
    result = [self ljU6ReadPorts:&fioState EIOState:&eioState CIOState:&cioState];
    if (result < 0) {
        [deviceLock unlock];
        NSLog(@"LabJackDataDevice -readLeverDI: error reading DI: received %ld", result);
        return NO;
    }
    elapsedTimeS = [LLSystemUtil getTimeS] - startTimeS;
    [deviceLock unlock];
    allCount++;
    if (elapsedTimeS > kMaxAllowedTimeS) {
        slowCount++;
        if ((slowCount < 20) || (slowCount % 10 == 0)) {
            slowPercent = 100.0 * ((double)slowCount + 1) / ((double)allCount);
            NSLog(@"LabJackDataDevice read port elapsed: this %.3fms, >%.0f ms %ld/%ld times (%4.3f%%)",
                     elapsedTimeS / 1000.0, kMaxAllowedTimeS / 1000.0, slowCount, allCount, slowPercent);
        }
    }
    lever1State = (fioState >> LJU6_LEVER1_FIO) & 0x01;
    lever2State = (fioState >> LJU6_LEVER2_FIO) & 0x01;
    [self debounceState:&lever1State lastState:&lastLever1State lastTimeS:&lastLever1TransitionTimeS];
    [self debounceState:&lever2State lastState:&lastLever2State lastTimeS:&lastLever2TransitionTimeS];
    *outLever1 = lever1State;
    *outLever2 = lever2State;
    return(YES);
}

- (float)AIPeriodMSForChannel:(long)channel;
{
    if (ljHandle == NULL) {
        return 0;
    }
    if (channel >= self.AIPeriodMS.count) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LabJackU6DataDevice" informativeText:[NSString stringWithFormat:
               @"Requested sample period %ld of %lu for device %@",
               channel, (unsigned long)self.AIPeriodMS.count, [self name]] terminateAfter:YES];
    }
    return [self.AIPeriodMS[channel] floatValue];
}

- (void)pollSamples;
{
    @autoreleasepool {
        pollThread = [NSThread currentThread];
        while (YES) {
            if (shouldKillPolling) {
                pollThread = nil;
                [NSThread exit];
            }
            [dataLock lock];
            [self readLeverDI:&lever1 lever2:&lever2];
            values.samples++;
            [dataLock unlock];
            usleep(kUpdatePeriodUS);                                        // sleep 15 ms
        }
    }
}

- (NSArray *)newSampleData;
{
    // Lock, then copy pointers to the sample data
    
    if (ljHandle == NULL) {
        return nil;
    }
    return self.AIData;
}

- (BOOL)setAIPeriodMS:(float)newPeriodMS channel:(long)channel;
{
    if (ljHandle == NULL) {
        return NO;
    }
    if (channel >= self.AIPeriodMS.count) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LabJackU6DataDevice" informativeText:[NSString stringWithFormat:
                   @"Attempt to set sample period %ld of %lu for device %@",
                   channel, (unsigned long)self.AIPeriodMS.count, [self name]] terminateAfter:YES];
    }
    self.AIPeriodMS[channel] = @(newPeriodMS);
    return YES;
}

- (BOOL)setupU6PortsAndRestartIfDead;
{
    BOOL result = YES;
    
    if (ljHandle == NULL) {
        return NO;
    }
    [deviceLock lock];
    // Do physical port setup
    if (![self ljU6ConfigPorts] && ![self ljU6ConfigPorts] && ![self ljU6ConfigPorts]) {
        NSLog(@"LJU6 found dead, restarting");
        libusb_reset_device((libusb_device_handle *)ljHandle);          // patched usb library uses ReEnumerate
        closeUSBConnection(ljHandle);
        [NSThread sleepForTimeInterval:5.0];
        NSLog(@"Sleeping for 5.0 s after restarting LJU6");
        if ( (ljHandle = openUSBConnection(-1)) == NULL) {
            NSLog(@"Error: could not reopen USB U6 device after reset; U6 will not work now.");
            result = NO;
        }
        if (![self ljU6ConfigPorts]) {
            NSLog(@"Error configuring U6 after restart, U6 will not work now.  Check for patched version of libusb with reenumerate call.\n");
            result = NO;  // no cleanup needed
        }
    }
    [deviceLock unlock];
    return result;
}

@end
