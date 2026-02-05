//
// LLMCCDAQDataDevice.m
// Lablib
//
// Copyright 2007-2026 All rights reserved.
//
/*
 We use two MCC devices: USB-2627 and USB-DIO32HS.  The USB-2627 is used for analog out (AO) for timed TTL
 signal that control the juice solenoid and the shutter.  The USB-DIO32HS is used for scanned digital input (DI)
 used for making timestamps for photodiode, lever releases, licks, etc.  The USB-DIO32HS is also used for a
 16-bit asynchronous output word that sends codes to the Blackrock Cerebus during physiology experiments.
 */

@import AppKit;
#include "uldaq.h"
#include <dlfcn.h>

#import "LLMCCDAQConfigure.h"
#import "LLMCCDAQDataDevice.h"
#import <Lablib/LLPulseTrainDevice.h>
#import <Lablib/LLNoiseProfile.h>
#import <Lablib/LLOptoTrain.h>
#import <Lablib/LLPluginController.h>
#import <Lablib/LLPowerCalibrator.h>
#import <Lablib/LLPulseProfile.h>
#import <Lablib/LLSystemUtil.h>

typedef NS_ENUM(long, DigitalPort) {kPortA, kPortB, kPortC, kDigitalPorts};

#define kAOScanRateHz           10000.0                     // scan rate (a scan is a complete set of channel samples)
#define kAOScansPerMS           (kAOScanRateHz / 1000.0)
#define kAIBufferSize           (kDIBufferSize * kNumAIChannels)
#define kAIScanRateHz           1000.0
#define kDIBufferSize           4096
#define kDIPort                 kPortB                      // second port, DI Scan (16-bits, Port 1)
#define kDIScanRateHz           1000.0
#define kDOBufferSize           4096
#define kDOPort                 kPortA                      // first port, DO Scan and Async (16-bits, Port 0)
#define kDOScanRateHz           1000.0
#define kDutyCycle               0.5
#define kNumAOChannels          4
#define kNumAsyncDigitalBits    16
#define kOffChannelOffset       8
#define kNumAIChannels          16
#define kRewardTimer            0
#define kShutterTimer           1
#define kPDTestWaitTimeUS       250000
#define kUsePhotoDiode          [[NSUserDefaults standardUserDefaults] boolForKey:@"LLUsePhotodiode"]
#define kUSToWait               75000

#define UL2627_DIAG_BG(h, ctx) do { UL2627_ReportBackgroundActivity((h), (ctx)); } while (0)

@interface LLMCCDAQDataDevice() {
    NSMutableArray          *AIArray;
    NSLock                  *AILock;
    Range                   AIRange;
    int                     AOStartChannel;
    int                     AOEndChannel;
    Range                   AORange;
    double                  *AIBuffer;
    unsigned long           currentAsyncDOBits;
    DaqDeviceDescriptor     devDescriptors[kMaxMCCDevices];
    NSLock                  *deviceLock;
    NSMutableArray          *DIArray;
    unsigned long long      *DIBuffer;
    NSLock                  *DILock;
    DigitalPortType         DIPortType;                // Port 1 (16 bit) on USB-DIO32HS used for input and output
    NSLock                  *DOLock;
    unsigned long long      *DOBuffer;
    DigitalPortType         DOPortType;                // Port 1 (16 bit) on USB-DIO32HS used for input and output
    BOOL                    killAIThread;
    BOOL                    killDIThread;
    double                  monitorStartTimeS;
    long                    numChannelsSampled;          // number of channels sampled
    unsigned int            numDevices;
    NSThread                *pollAIThread;
    NSThread                *pollDIThread;
    DaqDeviceHandle         USBDIO32HSHandle;
    DaqDeviceHandle         USB2627Handle;
    LLMCCDAQMonitorValues   values;
}

@property (retain) LLMCCDAQConfigure *configurer;

@end

@implementation LLMCCDAQDataDevice

- (void *)allocateBuffer:(unsigned long)sizeBytes;
{
    void *buffer = malloc(sizeBytes);
    if (buffer == NULL) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLMACDAQDITask"
                                                informativeText:@"Failed to allocate buffer." terminateAfter:YES];
    }
    return buffer;
}

- (float)AOPeriodMSForChannel:(long)channel;
{
    return 1.0 / kAOScansPerMS;
}

- (void)configure;
{
    [self disableData];
    [self.configurer configure];
    [self saveConfiguration];
}

- (UlError)connectDevice:(DaqDeviceHandle)handle;
{
    int connected;
    UlError err = ERR_NO_ERROR;
    
    err = ulIsDaqDeviceConnected(handle, &connected);
    if (err == ERR_NO_ERROR) {
        NSLog(@"LLMCCDAQ:connectDevice %lld connected:%d", handle, connected);
        if (connected == 0) {
            ulConnectDaqDevice(handle);          // establish a connection to the DAQ device
            err = ulIsDaqDeviceConnected(handle, &connected);
            if (err == ERR_NO_ERROR) {
                NSLog(@"LLMCCDAQ:connectDevice %lld re-connect:%d", handle, connected);
            }
        }
    }
    [self logError:err];
    return err;
}

- (void)dealloc;
{
    if (AIBuffer) {
        free(AIBuffer);
    }
    if (DIBuffer) {
        free(DIBuffer);
    }
    if (DOBuffer) {
        free(DOBuffer);
    }
}

- (NSArray *)deviceAIData;
{
    // Lock, copy sample data, clear data buffers to continue sampling
    NSMutableArray *sampleResults = [[NSMutableArray alloc] init];
    [AILock lock];
    for (long channel = 0; channel < kNumAIChannels; channel++) {
        sampleResults[channel] = [NSData dataWithData:AIArray[channel]];
        ((NSMutableData *)AIArray[channel]).length = 0;
    }
    [AILock unlock];
    return sampleResults;
}

- (NSArray *)deviceDIData;
{
    NSMutableArray *timestampResults = [[NSMutableArray alloc] init];

    // Lock, copy timestamp data, create new data buffers to continue sampling
    [DILock lock];
    for (long channel = 0; channel < kNumDIBits; channel++) {
        timestampResults[channel] = [NSData dataWithData:DIArray[channel]];
        ((NSMutableData *)DIArray[channel]).length = 0;
    }
    [DILock unlock];
    return timestampResults;
}

- (void)digitalOutputBits:(unsigned long)bits;      // output a bit pattern
{
    if (!self.devicePresent) {
        return;
    }
    BOOL tryLock = [DOLock tryLock];
    if (!tryLock) {
        NSLog(@"MCC digitalOutputBits lock was blocked for bits");
        [DOLock lock];
        NSLog(@"MCC got the lock now");
    }
//    [DOLock lock];
    ScanStatus status;
    TransferStatus xferStatus;
    ulDOutScanStatus(USBDIO32HSHandle, &status, &xferStatus);
    if (status == SS_RUNNING) {
        NSLog(@"MCC digitalOutputBits *** scan was SS_RUNNING on entry");
    }
    ulDOut(USBDIO32HSHandle, DOPortType, (unsigned long long)bits);
    currentAsyncDOBits = bits;
    [DOLock unlock];
}

// turn a set of bits off.  Any bit in argument that is 1 will be set to 0. Others remain unchanged.
- (void)digitalOutputBitsOff:(unsigned long)bits;
{
    [self digitalOutputBits:currentAsyncDOBits & ~bits];
}

// turn a set of bits on. Any bit in argument that is 1 will be set to 1. Others remain unchanged.
- (void)digitalOutputBitsOn:(unsigned long)bits;
{
    [self digitalOutputBits:currentAsyncDOBits | bits];
}

// For reasons I haven't worked out yet, the DO scan seems to remain SS_RUNNING for ~280 ms after all the
// words have been output.  For this reason, we wait only until all the words have been output. Because the
// DO might be running when we return on the next call, we always make sure it is stopped before we set
// up a scan.

- (void)digitalOutputPairs:(OutputPair *)pairBuffer count:(unsigned short)numPairs;
{
    char errMsg[ERR_MSG_LEN];
    
    if (!self.devicePresent) {
        return;
    }
    BOOL tryLock = [DOLock tryLock];
    if (!tryLock) {
        NSLog(@"MCC digitalOutputPairs lock was blocked for outputting %d pairs", numPairs);
        [DOLock lock];
        NSLog(@"MCC got the lock now");
    }
    for (unsigned short pair = 0; pair < numPairs; pair++) {
        if (!(pairBuffer[pair].code & 0x8000)) {
            pairBuffer[pair].code |= 0x8000;
            NSLog(@"LLMCCDAQDataDevice:digitalOutputPairs: badly formatted pair code: %d %d", pairBuffer[pair].code,
                  pairBuffer[pair].data);
        }
        if (pairBuffer[pair].data & 0x8000) {
            pairBuffer[pair].data &= 0x7fff;
            NSLog(@"LLMCCDAQDataDevice:digitalOutputPairs: badly formatted pair data: %d %d", pairBuffer[pair].code,
                  pairBuffer[pair].data);
        }
        DOBuffer[pair * 2] = pairBuffer[pair].code;
        DOBuffer[pair * 2 + 1] = pairBuffer[pair].data;
    }
    UlError err;
    double rateHz = self.digitalOutRateHz;
    err = ulDOutScan(USBDIO32HSHandle, DOPortType, DOPortType, numPairs * 2, &rateHz,
                     SO_DEFAULTIO, DOUTSCAN_FF_DEFAULT, DOBuffer);
    self.digitalOutRateHz = rateHz;
    if (err != noErr) {
        ulGetErrMsg(err, errMsg);
        NSLog(@"   digitalOutputPairs: Error %s (%u) from ulDOutScan", errMsg, err);
    }
    // MCC provides a ulDOutScanWait() function, which would seem like the correct approach. However, that function
    // routinely waits 250 ms before it checks for completion. That is too slow.  Unfortunately, the ulDOutScanStatus()
    // function also seems to be deficient.  It immediately reports that all values have been output, regardless of
    // whether they have or not.  Our approach is to sleep an appropriate period.  We check that ulDOutScanStatus()
    // reports no errors, but that's probably not reliable.  One thing we must do is shut down the scan because the
    // Universal Library functions don't seem to do that for 250 ms, and the device won't be available for further
    // action.

    // Wait long enough for the scan to complete
    usleep(numPairs * 2 / self.digitalOutRateHz * 1000000.0 + 2000.0);
    // Check that there are no overt errors
    ScanStatus status;
    TransferStatus xferStatus;
    do {
        err = ulDOutScanStatus(USBDIO32HSHandle, &status, &xferStatus);
        if (err != noErr) {
            ulGetErrMsg(err, errMsg);
            NSLog(@"   digitalOutputPairs: Error %s (%u) from ulDOutScanStatus", errMsg, err);
        }
        if (xferStatus.currentTotalCount < numPairs * 2) {
            ulGetErrMsg(err, errMsg);
            NSLog(@"   digitalOutputPairs: Sent only %llu of %d words", xferStatus.currentTotalCount, numPairs * 2);
        }
    } while (status == SS_RUNNING && xferStatus.currentTotalCount < numPairs * 2);
    currentAsyncDOBits = pairBuffer[numPairs - 1].data;
    err = ulDOutScanStop(USBDIO32HSHandle);
    if (err != noErr) {
        ulGetErrMsg(err, errMsg);
        NSLog(@"   digitalOutputPairs: Error %s (%u) from ulDOutScanStop", errMsg, err);
    }
    [DOLock unlock];
}

- (void)disableData;
{
    if (self.dataEnabled) {                          // toggle from ON to OFF
        values.cumulativeTimeMS = ([LLSystemUtil getTimeS] - monitorStartTimeS) * 1000.0;
        [deviceLock lock];
        [self stopScanOfType:kAnalogInputType];
        [self stopScanOfType:kDigitalInputType];
        [deviceLock unlock];
        values.sequences = 1;
        [self.monitor sequenceValues:values];
        self.dataEnabled = NO;
        [self disableDevice];
    }
}

// Debugging log to display the contents of the AO buffer.

- (void)displayBuffer:(NSString *)header;
{
    // Display the contents of the array showing 1 sample every 10 ms for 100 ms
    NSString *logString = [NSString stringWithFormat:@"   %@ self.AOScanData.bytes (10 ms steps):", header];
    for (long sample = 0; sample < 20; sample++) {
        int bin = sample * 10 * kAOScansPerMS;
        if (bin > self.numSamples) {
            break;
        }
        logString = [logString stringByAppendingFormat:@" %.1f", ((double *)self.AOScanData.bytes)[bin]];
    }
    NSLog(@"%@", logString);
}

- (void)enableData;
{
    if (!self.dataEnabled) {                               // toggle from OFF to ON
        [deviceLock lock];
        if (enabledAIChannels != 0) {                               // if AI channels enabled
            if ([self startScanOfType:kAnalogInputType]) {
                self.dataEnabled = YES;
            }
        }
        if (enabledDIChannels != 0) {                               // if DI channels enabled
            if ([self startScanOfType:kDigitalInputType] && self.deviceEnabled == NO) {
                self.dataEnabled = YES;
            }
        }
        if (self.dataEnabled) {
            [self.monitor initValues:&values];
            monitorStartTimeS = [LLSystemUtil getTimeS];
        }
        else {
            self.dataEnabled = YES;
        }
        [deviceLock unlock];
    }
}

- (instancetype)init;
{
    long long info;
    
    // If the MCC libraries aren't install, don't do anything
    if (!dlopen_preflight("/usr/local/lib/libuldaq.dylib")) {
        NSLog(@"LLMCCDAQDataDevice: /usr/local/lib/libuldaq.dylib not found");
        return nil;
    }
    if ((self = [super init]) != nil) {
        self.name = @"MCCDAQ";
        deviceLock = [[NSLock alloc] init];
        AILock = [[NSLock alloc] init];                 // lock to protect AI buffers
        DILock = [[NSLock alloc] init];                 // lock to protect DI buffers
        DOLock = [[NSLock alloc] init];            // lock to protect DOAsync word
        _configurer = [[LLMCCDAQConfigure alloc] init:self];
        _monitor = [[LLMCCDAQMonitor alloc] initWithID:@"LLMCCDAQ" description:@"MCCDAQ Monitor"];
        // We must allocate buffers based on the number of channels whether or not the MCC devices are present.
        // For that purpose, we set default channel numbers here.
        self.numDeviceAIChannels = kNumAIChannels;
        self.numDeviceAOChannels = kNumAOChannels;
        self.numDeviceDIChannels = kNumAsyncDigitalBits;

        DaqDeviceInterface interfaceType = USB_IFC;
        UlError err = ERR_NO_ERROR;
        numDevices = kMaxMCCDevices;
        err = ulGetDaqDeviceInventory(interfaceType, devDescriptors, &numDevices); // get all MCC devices
        if (err != ERR_NO_ERROR || numDevices <= 0) {
            NSLog(@"LLMCCDAQ found no devices");
            goto end;
        }
        [self setupDevices];
        if (self.devicePresent) {
            // Initialize Analog Input
            ulAIGetInfo(USB2627Handle, AI_INFO_NUM_CHANS_BY_MODE, AI_SINGLE_ENDED, &info);
            self.numDeviceAIChannels = info;            // get actual channel count
            ulAIGetInfo(USB2627Handle, AI_INFO_SE_RANGE, 0, &info);
            AIRange = (Range)info;

            // Initialize Digital I/O
            ulDIOGetInfo(USBDIO32HSHandle, DIO_INFO_PORT_TYPE, kDIPort, &info);
            DIPortType = (DigitalPortType)info;
            ulDIOGetInfo(USBDIO32HSHandle, DIO_INFO_PORT_TYPE, kDOPort, &info);
            DOPortType = (DigitalPortType)info;

            ulAOGetInfo(USB2627Handle, AO_INFO_NUM_CHANS, 0, &info);
            self.numDeviceAOChannels = info;            // get actual channel count
            err = ulAOGetInfo(USB2627Handle, AO_INFO_RANGE, 0, &info);
            AORange = (Range)info;
            
            // The Cone lab uses an external circuit to get external triggers from the photodiode or lever to
            // the MCC. The OptoTrain plugin controls these gates directly.  For legacy plugins running with that
            // circuit in place, set the gates to allow the photodiode to work.
            [self setTimer:kDiodeGateTimer state:TMRIS_HIGH];
            [self setTimer:kLeverGateTimer state:TMRIS_LOW];

            // set up for notification of waking from sleep -- we need to set up again after sleep
            [[[NSWorkspace sharedWorkspace] notificationCenter] addObserver:self selector:@selector(receiveWakeNote:)
                        name:NSWorkspaceDidWakeNotification object: NULL];
        }
    end: 
        // Allocate the buffers regardless
        AIBuffer = [self allocateBuffer:kAIBufferSize * sizeof(double)];
        AIArray = [[NSMutableArray alloc] init];
        for (long c = 0; c < self.numDeviceAIChannels; c++) {
            AIArray[c] = [[NSMutableData alloc] init];
        }
        DIArray = [[NSMutableArray alloc] init];
        for (long c = 0; c < kNumDIBits; c++) {
            DIArray[c] = [[NSMutableData alloc] init];
        }
        DIBuffer = [self allocateBuffer:kDIBufferSize * sizeof(unsigned long long)];
        DOBuffer = [self allocateBuffer:kDOBufferSize * sizeof(unsigned long long)];
        [self initDataAndDefaultAIPeriodMS:5.0 defaultDIMS:1.0 defaultAOPeriodMS:0.1];
        [self logError:err];
    }
    return self;
}

- (void)logError:(UlError)err;
{
    if (err != ERR_NO_ERROR) {
        char errMsg[ERR_MSG_LEN];
        ulGetErrMsg(err, errMsg);
        NSLog(@"MCCDAQ Error Code: %d; Message: %s", err, errMsg);
    }
}

- (double *)makeRamp:(double *)pT channels:(long)numChan durMS:(double)durMS startV:(double)startV endV:(double)endV;
{
    long numSamples = durMS * kAOScansPerMS;
    if (numSamples < 1) {                                           // don't do anything on 0 ms intervals
        if (endV != startV) {                                       // unless there is a change in voltage
            *pT = endV;
            pT += numChan;                                          // hop over samples for other channels
        }
        return pT;
    }
    for (long sample = 0; sample < numSamples - 1; sample++) {      // n-1 to ensure final value is exactly endV
        *pT = startV + (sample + 1) * (endV - startV) / numSamples; // n+1 to ensure we start ramp with first value
        pT += numChan;                                              // hop over samples for other channels
    }
    *pT = endV;                                                     // end exactly on endV
    pT += numChan;
    return pT;
}

- (void)pollAISamples
{
    ScanStatus status;
    TransferStatus transferStatus;
    UlError err;

    unsigned long scansRead = 0;                              // total sample scans read
    @autoreleasepool {
        pollAIThread = [NSThread currentThread];
        for (;;) {
            if (killAIThread) {
                break;
            }
            err = ulAInScanStatus(USB2627Handle, &status, &transferStatus);
            if (status != SS_RUNNING || err != ERR_NO_ERROR) {
                break;
            }
            if (transferStatus.currentScanCount > scansRead) {       // only collect whole scans (all channels)
                [AILock lock];
                while (transferStatus.currentScanCount > scansRead) {       // only collect whole scans (all channels)
                    for (long c = 0; c < numChannelsSampled; c++) {
                        short sample = AIBuffer[(scansRead * numChannelsSampled + c) % kAIBufferSize] + 0x8000;
                        [AIArray[c] appendBytes:&sample length:sizeof(short)];
                    }
                    scansRead++;
                }
                [AILock unlock];
            }
            usleep(25000);                                        // sleep 25 ms
        }
        pollAIThread = nil;
        [NSThread exit];
    }
}

- (void)pollDISamples
{
    unsigned short time;
    ScanStatus status;
    TransferStatus transferStatus;
    UlError err;

    unsigned long samplesRead = 0;                              // total samples read
    unsigned short inputWord;
    unsigned short lastWord = 0;
    unsigned short numOffChannels = 2;
    @autoreleasepool {
        pollDIThread = [NSThread currentThread];
        for (;;) {
            if (killDIThread) {
                break;
            }
            err = ulDInScanStatus(USBDIO32HSHandle, &status, &transferStatus);
            if (status != SS_RUNNING || err != ERR_NO_ERROR) {
                break;
            }
            [DILock lock];
            while (transferStatus.currentScanCount > samplesRead) {
                inputWord = DIBuffer[samplesRead % kDIBufferSize];
                if (samplesRead == 0) {                             // start of sampling, special handling for offs
                    time = 0;
                    for (long c = 0; c < kOffChannelOffset; c++) {
                        if (enabledDIChannels & (0x01 << c)) {      // for each enabled timestamp channel
                            if (inputWord & (0x01 << c)) {
                                [DIArray[c] appendBytes:&time length:sizeof(unsigned short)];
                            }
                            else if (c < numOffChannels) {
                                [DIArray[c + kOffChannelOffset] appendBytes:&time length:sizeof(unsigned short)];
                            }
                        }
                    }
                    lastWord = inputWord;
                    samplesRead++;
                }
                while (transferStatus.currentScanCount > samplesRead) {
                    inputWord = DIBuffer[samplesRead % kDIBufferSize];
                    time = samplesRead;
                    for (long c = 0; c < kOffChannelOffset; c++) {
                        unsigned short bit = 0x01 << c;
                        if (enabledDIChannels & bit) {      // for each enabled timestamp channel
                            if (inputWord & bit && !(lastWord & bit)) {
                                [DIArray[c] appendBytes:&time length:sizeof(unsigned short)];
                            }
                            else if (c < numOffChannels && !(inputWord & bit) && (lastWord & bit)) {
                                [DIArray[c + kOffChannelOffset] appendBytes:&time length:sizeof(unsigned short)];
                           }
                        }
                    }
                    lastWord = inputWord;
                    samplesRead++;
                }
                samplesRead++;
            }
            [DILock unlock];
            usleep(25000);                                        // sleep 25 ms
        }
        pollDIThread = nil;
        [NSThread exit];
    }
}

- (void)receiveWakeNote:(NSNotification*)note;
{
    NSLog(@"receiveWakeNote: %@", [note name]);
    [self setupDevices];
}
 
// The lab's reward controller hardware (homemade) uses inverted TTL logic (1 is off; 0 is on).
// TTL output to control the reward appears on the USB-2627 Timer 0.
- (void)rewardMS:(long)rewardMS;
{
    double initDelay = 0.0;
    double dutyCycle = 0.5;                                             // can't use duty cycle of 1.0
    double timerFreqHz = 500.0 / rewardMS;                              // so divide down the frequency

    ulTmrPulseOutStart(USB2627Handle, kRewardTimer, &timerFreqHz, &dutyCycle, 1, &initDelay, TMRIS_HIGH, PO_DEFAULT);
}

- (void)setAOChannel:(long)channel powerTo:(float)powerMW;
{
    double voltage = powerMW;

    LLPowerCalibrator *calibrator = (LLPowerCalibrator *)self.AOCalibrators[channel];
    if (self.AOCalibrators[channel] != [NSNull null] && calibrator.calibrated) {
        voltage = [calibrator voltageForMW:powerMW];
    }
    ulAOut(USB2627Handle, (int)channel, AORange, AOUT_FF_DEFAULT, voltage);
}

- (void)setAOPowerToMinimum;
{
    for (int channel = 0; channel < kNumAOChannels; channel++) {
        [self setAOPowerToMinimumForChannel:channel];
    }
}

- (void)setAOPowerToMinimumForChannel:(long)channel;
{
    double powerMW = 0.0;
    
    LLPowerCalibrator *calibrator = (LLPowerCalibrator *)self.AOCalibrators[channel];
    if (self.AOCalibrators[channel] != [NSNull null] && calibrator.calibrated) {
        powerMW = calibrator.minimumMW;
    }
    [self setAOChannel:channel powerTo:powerMW];
}

- (BOOL)setAOPeriodMS:(float)newPeriodMS channel:(long)channel;
{
    return NO;
}

- (BOOL)setTimer:(long)timerChannel state:(long)timerState;
{
    double delay = 0.0;
    double dutyCycle = 0.5;                                                 // can't use duty cycle of 0.0
    double timerFreqHz = 32000000.0;                                        // so set frequency for one clock pulse
    BOOL result = NO;
    
    if (timerState >= TMRIS_LOW && timerState <= TMRIS_HIGH) {
        ulTmrPulseOutStart(USB2627Handle, (int)timerChannel, &timerFreqHz, &dutyCycle, 1, &delay,
                           (TmrIdleState)timerState, PO_DEFAULT);
        result = YES;
    }
    return result;
}

- (void)setupAOPulse0:(LLPulseProfile *)pulse0 pulse1:(LLPulseProfile *)pulse1;
{
    long numChannels, numChannelSamples;
    double *scanData, *lastRampSample;
    double *pT = NULL;

    if (pulse0 == nil) {
        return;
    }
    if (pulse1 == nil) {
        numChannels = 1;
        numChannelSamples = pulse0.totalDurationMS * kAOScansPerMS;
    }
    else {
        numChannels = kAOPairChannels;
        numChannelSamples = MAX(pulse0.totalDurationMS, pulse1.totalDurationMS) * kAOScansPerMS;
    }
    if (numChannelSamples <= 0) {                                   // don't do anything if the total time is zero
        return;
    }
    numChannelSamples += 10;                                        // leave room for integer rounding errors
    long numTrainSamples = numChannelSamples * numChannels;
    lastRampSample = scanData = malloc(numTrainSamples * sizeof(double));
    LLPulseProfile *profiles[kAOPairChannels] = {pulse0, pulse1};
    for (long pulse = 0; pulse < numChannels; pulse++) {
        pT = &scanData[pulse];                                      // offset pointer to start of channel's samples
        LLPulseProfile *theProfile = profiles[pulse];
        // If the profile is nil, just zero out the samples for this channel
        if (theProfile == nil) {
            for (long sample = 0; sample < numChannelSamples; sample++) {
                *pT = 0;
                pT += numChannels;                                  // hop over samples for other channels
            }
            continue;                                               // on to the next pulse channel
        }
        // If the pre ramp and duration are zero, pass the start power through to the pulse
        if (theProfile.preRampMS == 0 && theProfile.preDurationMS == 0) {
            theProfile.prePowerMW = theProfile.startPowerMW;
        }
        // If the pulse ramp and duration are zero, pass the delay power through to the post ramp
        if (theProfile.pulseRampMS == 0 && theProfile.pulseDurationMS == 0) {
            theProfile.pulsePowerMW = theProfile.prePowerMW;
        }
        // If the post ramp and duration are zero, pass the pulse power through to the end ramp
        if (theProfile.postRampMS == 0 && theProfile.postDurationMS == 0) {
            theProfile.postPowerMW = theProfile.pulsePowerMW;
        }
        // If the end ramp duration is zero, we will go directly to endPowerMW
        LLPowerCalibrator *calibrator = (LLPowerCalibrator *)self.AOCalibrators[pulse];
        double startV = [calibrator voltageForMW:theProfile.startPowerMW];
        double preV = [calibrator voltageForMW:theProfile.prePowerMW];
        double pulseV = [calibrator voltageForMW:theProfile.pulsePowerMW];
        double postV = [calibrator voltageForMW:theProfile.postPowerMW];
        double endV = [calibrator voltageForMW:theProfile.endPowerMW];
        // Add each of the components of the profile in succession
        pT = [self makeRamp:pT channels:numChannels durMS:theProfile.preDelayMS startV:startV endV:startV];
        pT = [self makeRamp:pT channels:numChannels durMS:theProfile.preRampMS startV:startV endV:preV];
        pT = [self makeRamp:pT channels:numChannels durMS:theProfile.preDurationMS startV:preV endV:preV];
        pT = [self makeRamp:pT channels:numChannels durMS:theProfile.pulseRampMS startV:preV endV:pulseV];
        pT = [self makeRamp:pT channels:numChannels durMS:theProfile.pulseDurationMS startV:pulseV endV:pulseV];
        pT = [self makeRamp:pT channels:numChannels durMS:theProfile.postRampMS startV:pulseV endV:postV];
        pT = [self makeRamp:pT channels:numChannels durMS:theProfile.postDurationMS startV:postV endV:postV];
        pT = [self makeRamp:pT channels:numChannels durMS:theProfile.endRampMS startV:postV endV:endV];
        lastRampSample = MAX(lastRampSample, pT);
        // We don't know which pulse will end later, so we pad out to the end for both
        while (pT < scanData + numTrainSamples) {
            *pT = endV;
            pT += numChannels;
        }
    }
    self.numSamples = (int)(lastRampSample - scanData); // trim to the actual number of samples
    self.samplesPerChannel = self.numSamples / numChannels; // trim to the actual number of samples
    AORateHz = kAOScansPerMS;
    AOStartChannel = 0;
    AOEndChannel = (int)numChannels - 1;
    self.AOScanData = [NSData dataWithBytes:scanData length:self.numSamples * sizeof(double)];
    free(scanData);
}

- (void)setupAOPulse0MW:(float)pulse0MW duration0MS:(long)dur0MS delay0MS:(long)delay0MS
               pulse1MW:(float)pulse1MW duration1MS:(long)dur1MS delay1MS:(long)delay1MS;
{
    long sample;
    double pulse0V, pulse1V, off0V, off1V;

    long pulse0Samples = dur0MS * kAOScansPerMS;
    long pulse1Samples = dur1MS * kAOScansPerMS;
    long delay0Samples = delay0MS * kAOScansPerMS;
    long delay1Samples = delay1MS * kAOScansPerMS;
    long numChannelSamples = MAX(pulse0Samples + delay0Samples, pulse1Samples + delay1Samples) + 1;
    if (numChannelSamples <= 1) {                   // do nothing if pulse durations are both zero
        return;
    }
    LLPowerCalibrator *calibrator = (LLPowerCalibrator *)self.AOCalibrators[0];
    if (calibrator == nil) {
        return;
    }
    pulse0V = [calibrator voltageForMW:pulse0MW];
    off0V = [calibrator voltageForMW:[calibrator minimumMW]];
    calibrator = (LLPowerCalibrator *)self.AOCalibrators[1];
    if (calibrator == nil) {
        return;
    }
    pulse1V = [calibrator voltageForMW:pulse1MW];
    off1V = [calibrator voltageForMW:[calibrator minimumMW]];
    long numTrainSamples = numChannelSamples * kAOPairChannels;
    double *train = malloc(numTrainSamples * sizeof(double));
    double *pT = train;
    for (sample = 0; sample < numChannelSamples - 1; sample++) {
        *pT++ = (sample < delay0Samples) ? off0V : ((sample < delay0Samples + pulse0Samples) ? pulse0V : off0V);
        *pT++ = (sample < delay1Samples) ? off1V : ((sample < delay1Samples + pulse1Samples) ? pulse1V : off1V);
    }
    for ( ; sample < numChannelSamples; sample++) {
        *pT++ = off0V;
        *pT++ = off1V;
    }
    self.AOScanData = [NSData dataWithBytes:train length:numTrainSamples * sizeof(double)];
    free(train);
}

- (void)setupAONoise:(LLNoiseProfile *)profile channel:(long)channel meanPowerMW:(float)meanPowerMW
                                pulseContrast:(float)pulseContrast outputRateHz:(float)outputRateHz;
{
    LLPowerCalibrator *calibrator;
    
    AOStartChannel = AOEndChannel = (int)channel;
    if (self.AOCalibrators[0] != [NSNull null]) {
        calibrator = (LLPowerCalibrator *)self.AOCalibrators[0];
    }
    float offMW = meanPowerMW - (meanPowerMW - calibrator.minimumMW) * pulseContrast;
    float onMW = meanPowerMW + meanPowerMW * pulseContrast;
    float offV = [calibrator voltageForMW:offMW];
    float onV = [calibrator voltageForMW:onMW];
    [profile makeTrainWithRate:outputRateHz / 1000.0 offV:offV onV:onV offMW:offMW onMW:onMW numChannels:1];
    self.numSamples = self.samplesPerChannel = (int)profile.numTrainSamples;
    AORateHz = outputRateHz;
    self.AOScanData = profile.pulseTrain;
}

// Load the parameters needed for an opto train AO scan
- (void)setupAOOptoTrain:(OptoTrainData)optoTrain channel:(long)channel outputRateHz:(float)outputRateHz;
{
    if (!self.devicePresent || optoTrain.trainDurMS == 0) {
        return;
    }
    if (channel >= kNumAOChannels) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLMCCDAQDataDevice:setupAOOptoTrain: " informativeText:
         [NSString stringWithFormat:@"Channel %ld requested. Only %d channels are available", channel, kNumAOChannels]];
        return;
    }
    long pulseDurMS = (optoTrain.rampUpMS + optoTrain.pulseDurMS + optoTrain.rampDownMS);
    long numPulses = (optoTrain.trainDurMS + optoTrain.pulsePeriodMS - pulseDurMS) / optoTrain.pulsePeriodMS;
    self.numSamples = self.samplesPerChannel = (optoTrain.trainDurMS + optoTrain.preDelayMS) * kAOScansPerMS;
    if (self.numSamples <= 0) {                                     // don't do anything if the total time is zero
        return;
    }
    double *scanData = malloc(self.numSamples * sizeof(double));
    LLPowerCalibrator *calibrator = (LLPowerCalibrator *)self.AOCalibrators[channel];
    double minValue = calibrator.minimumMW;
    for (long sample = 0; sample < self.numSamples; sample++) {    // assign minimum power to entire buffer
        scanData[sample] = minValue;
    }
    double pulseValue = [calibrator voltageForMW:optoTrain.pulsePowerMW];
    if (optoTrain.pulsePowerMW > 0.0 && pulseDurMS > 0 && numPulses > 0) {
        long rampUpScans = optoTrain.rampUpMS * kAOScansPerMS;
        long pulseScans = optoTrain.pulseDurMS * kAOScansPerMS;
        long rampDownScans = optoTrain.rampDownMS * kAOScansPerMS;
        float rampUpDelta = (rampUpScans > 0) ? (pulseValue - minValue) / rampUpScans : 0.0;
        float rampDownDelta = (rampDownScans > 0) ? (pulseValue - minValue) / rampDownScans : 0.0;
        for (long pulse = 0; pulse < numPulses; pulse++) {
            long sample = kAOScansPerMS * (optoTrain.preDelayMS + pulse * optoTrain.pulsePeriodMS);
            for (long count = 0; count < rampUpScans; count++) {
                scanData[sample++] = minValue + count * rampUpDelta;
            }
            for (long count = 0; count < pulseScans; count++) {
                scanData[sample++] = pulseValue;
            }
            for (long count = 0; count < rampDownScans; count++) {
                scanData[sample++] = pulseValue - count * rampDownDelta;
            }
        }
    }
    AORateHz = kAOScanRateHz;
    AOStartChannel = AOEndChannel = (int)channel;
    self.AOScanData = [NSData dataWithBytes:scanData length:self.numSamples * sizeof(double)];
    NSLog(@"MCCDAQDataDevice:setupAOOptoTrain self.AOScanData.bytes at %p", self.AOScanData.bytes);
    // Display the contents of the array showing 1 sample every 10 ms for 100 ms
    [self displayBuffer:@"Setup"];
    free(scanData);
}

- (void)setupAOTrain:(PulseTrainData *)pTrain;
{
    if (!self.devicePresent || pTrain == nil) {
        return;
    }
    if (pTrain->pulseType != kVoltagePulses && pTrain->pulseType != kMWPulses) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLMCCDAQDataDevice:setupAOTrain: "
                                   informativeText:@"Only kVoltagePulses or kMWPulses are allowed"];
        return;
    }
    if (pTrain->DAChannel >= kNumAOChannels) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLMCCDAQDataDevice:setupAOTrain: " informativeText:
                        [NSString stringWithFormat:@"Channel %ld requested. Only %d channels are available",
                        pTrain->DAChannel, kNumAOChannels]];
        return;
    }
    long gatePorchMS = (pTrain->doGate) ? pTrain->gatePorchMS : 0;
    self.numSamples = self.samplesPerChannel = (pTrain->durationMS + gatePorchMS) * kAOScansPerMS;
    if (self.numSamples <= 0) {                                     // don't do anything if the total time is zero
        return;
    }
    double *scanData = malloc(self.numSamples * sizeof(double));
    LLPowerCalibrator *calibrator = (LLPowerCalibrator *)self.AOCalibrators[pTrain->DAChannel];
    double minValue = (pTrain->pulseType == kVoltagePulses) ? 0 : calibrator.minimumMW;
    for (long sample = 0; sample < self.numSamples; sample++) {    // assign zero (voltage) to entire buffer
        scanData[sample] = minValue;
    }
    if (pTrain->amplitude > 0.0) {
        long pulseSamples = kAOScansPerMS * pTrain->pulseWidthUS / 1000;
        long periodSamples = kAOScansPerMS * 1000.0 / pTrain->frequencyHZ;
        double pulseValue = (pTrain->pulseType == kVoltagePulses) ?
        pTrain->amplitude : [calibrator voltageForMW:pTrain->amplitude];
        for (long startSample = gatePorchMS * kAOScansPerMS; startSample < self.numSamples; startSample += periodSamples) {
            long endSample = MIN(startSample + pulseSamples, self.numSamples);
            for (long sample = startSample; sample < endSample; sample++) {
                scanData[sample] = pulseValue;
            }
        }
    }
    AORateHz = kAOScanRateHz;
    AOStartChannel = AOEndChannel = (int)pTrain->DAChannel;
    self.AOScanData = [NSData dataWithBytes:scanData length:self.numSamples * sizeof(double)];
    NSLog(@"MCCDAQDataDevice:setupAOTrain self.AOScanData.bytes at %p", self.AOScanData.bytes);
    free(scanData);
}

// Set up devices at initialization or after the machine has gone to sleep.  Do we need to disconnect first if we
// are waking up?
- (void)setupDevices;
{
    long long info;
    UlError err = ERR_NO_ERROR;
    
    self.deviceEnabled = self.dataEnabled = self.devicePresent = NO;
    for (long device = 0; device < numDevices; device++) {
        NSLog(@"LLMCCDAQDataDevice found %s (%s)", devDescriptors[device].productName, devDescriptors[device].uniqueId);
        if (strcmp(devDescriptors[device].productName, "USB-2627") == 0) {
            USB2627Handle = ulCreateDaqDevice(devDescriptors[device]);  // get handle to device
        }
        else if (strcmp(devDescriptors[device].productName, "USB-DIO32HS") == 0) {
            USBDIO32HSHandle = ulCreateDaqDevice(devDescriptors[device]);  // get handle to device
        }
    }
    if ((void *)USB2627Handle == nil || (void *)USBDIO32HSHandle == nil) {
        NSLog(@"MCCDAQ failed to find the two MCC devices needed (USB2627 & USBDIO32)");
        goto end;
    }
    ulConnectDaqDevice(USB2627Handle);
    ulConnectDaqDevice(USBDIO32HSHandle);
    // When we set up, we must configure the asynchronous DO port
    ulDIOGetInfo(USBDIO32HSHandle, DIO_INFO_PORT_TYPE, kDOPort, &info);
    DOPortType = (DigitalPortType)info;
    ulDConfigPort(USBDIO32HSHandle, (DigitalPortType)DOPortType, DD_OUTPUT);
    self.devicePresent = YES;
end:
    [self logError:err];
}

// We use a timer to set the level for shutter control. We run one quick cycle and then end up on the idle level,
// which can be set to be high or low.
- (void)shutter:(ShutterState)state;
{
    double initialDelay = 0.0;
    double dutyCycle = 0.5;                                                 // can't use duty cycle of 0.0
    double timerFreqHz = 32000000.0;                                        // so set frequency for one clock pulse
    TmrIdleState idleState = 0;
    
    switch (state) {
        case kShutterClosed:
            idleState = TMRIS_LOW;
            break;
        case kShutterOpen:
            idleState = TMRIS_HIGH;
            break;
        default:
            break;
    }
    if (idleState > 0) {
        ulTmrPulseOutStart(USB2627Handle, kShutterTimer, &timerFreqHz, &dutyCycle, 2, &initialDelay,
                                                                                    idleState, PO_DEFAULT);
    }
}

- (BOOL)startScanOfType:(TaskType)type;
{
    return [self startScanOfType:type allowExtTrigger:YES];
}

// Enable an AO scan. Typically the scan will start immediately if allowPhotoDiode is NO, but otherwise might
// be delayed until an external trigger arrives (on the EXTTTLTRG port).
- (BOOL)startScanOfType:(TaskType)type allowExtTrigger:(BOOL)allowExtTrigger;
{
    double scanRateHz;
    BOOL result = NO;
    
    if (!self.devicePresent) {
        return result;
    }
    switch (type) {
        case kAnalogInputType:
            if (enabledAIChannels == 0) {
                break;
            }
            for (numChannelsSampled = 16; !(enabledAIChannels & (0x1 << (numChannelsSampled - 1)));
                                                            numChannelsSampled--) {};
            scanRateHz = kAIScanRateHz;
            ulAInScan(USB2627Handle, 0, (int)numChannelsSampled - 1, AI_SINGLE_ENDED, AIRange, kAIBufferSize,
                            &scanRateHz, SO_DEFAULTIO | SO_CONTINUOUS, AINSCAN_FF_NOSCALEDATA, AIBuffer);
            if (pollAIThread == nil) {
                killAIThread = NO;
                [NSThread detachNewThreadSelector:@selector(pollAISamples) toTarget:self withObject:nil];
                result = YES;
            }
            else {
                NSLog(@"LLMCCDataDevice startScanOfType kAnalogInputType: poll thread found running unexpectedly");
            }
            break;
        // In the current implementation, we force all AO channels to have the same device and period.  We therefore
        // only need to call the device associated with the AO channel
        case kAnalogOutputType:
            if (self.AOScanData == nil) {
                result = NO;
                break;
            }
            BOOL useExtTrigger = allowExtTrigger &&
                                    [[NSUserDefaults standardUserDefaults] boolForKey:@"LLUsePhotodiode"];
            ScanOption scanOptions = SO_DEFAULTIO | SO_SINGLEIO | (useExtTrigger ? SO_EXTTRIGGER : 0);
            
            NSLog(@"MCCDAQDataDevice:startScanOfType self.AOScanData.bytes at %p, allowPD %hd, usephotodiode %hd",
                  self.AOScanData.bytes, allowExtTrigger, useExtTrigger);
            NSLog(@"MCCDAQDataDevice:startScanOfType startChan %d endChan %d, samples %d, rateHz %.0f",
                  AOStartChannel, AOEndChannel, self.numSamples, AORateHz);
            [self displayBuffer:@"StartScan"];

            UlError error = ulAOutScan(USB2627Handle, AOStartChannel, AOEndChannel, AORange, self.numSamples, &AORateHz,
                       scanOptions, AOUTSCAN_FF_DEFAULT, (double *)self.AOScanData.bytes);
            if (error != ERR_NO_ERROR) {
                char errMsg[ERR_MSG_LEN];
                ulGetErrMsg(error, errMsg);
                NSLog(@"MCCDAQDataDevice:startScanOfType errorCode: %d: %s", error, errMsg);
                UL2627_DIAG_BG(USB2627Handle, "After ulAOutScan failure:");
            }
            result = !useExtTrigger;
            break;
        case kDigitalInputType:
            if (enabledDIChannels == 0) {                               // no timestamp channels enabled
                break;
            }
            if (pollDIThread != nil) {
                ulDInScanStop(USBDIO32HSHandle);
                killDIThread = YES;                                          // wait for polling to stop
                NSLog(@"LLMCCDataDevice startScanOfType kDigitalInputType: poll thread found running unexpectedly (%p)", pollDIThread);
                while (pollDIThread != nil) {
                    usleep(100);
                }
            }
            scanRateHz = kDIScanRateHz;
            ulDConfigPort(USBDIO32HSHandle, (DigitalPortType)DIPortType, DD_INPUT);
            ulDInScan(USBDIO32HSHandle, (DigitalPortType)DIPortType, (DigitalPortType)DIPortType, kDIBufferSize,
                      &scanRateHz, SO_DEFAULTIO | SO_CONTINUOUS, DINSCAN_FF_DEFAULT, DIBuffer);
            killDIThread = NO;
            [NSThread detachNewThreadSelector:@selector(pollDISamples) toTarget:self withObject:nil];
            result = YES;
            break;
        case kDigitalOutputType:
        default:
            break;
    }
    return result;
}

- (BOOL)stopScanOfType:(TaskType)type;
{
    ScanStatus status;
    TransferStatus transferStatus;
    UlError err;
    BOOL result = NO;
    
    switch (type) {
    case kAnalogInputType:
        ulAInScanStop(USB2627Handle);
        killAIThread = YES;                                          // wait for polling to stop
        while (pollAIThread != nil) {
            usleep(100);
        }
        result = YES;
        break;
    case kAnalogOutputType:
        err = ulAOutScanStatus(USB2627Handle, &status, &transferStatus);
        if (err == ERR_NO_ERROR && status == SS_RUNNING) {
            NSLog(@"MCCDAQDataDevice:stopScanOfType self.AOScanData.bytes at %p", self.AOScanData.bytes);
           result = (ulAOutScanStop(USB2627Handle) == ERR_NO_ERROR);
            do {
                err = ulAOutScanStatus(USB2627Handle, &status, &transferStatus);
            } while (err == ERR_NO_ERROR && status == SS_RUNNING);
        }
        break;
    case kDigitalInputType:
        if (pollDIThread != nil) {
            ulDInScanStop(USBDIO32HSHandle);
            killDIThread = YES;                                          // wait for polling to stop
            while (pollDIThread != nil) {
                usleep(100);
            }
        }
        break;
    default:
        break;
    }
    return result;
}

- (void)terminate;
{    
    [deviceLock lock];
    ulDisconnectDaqDevice(USB2627Handle);
    ulDisconnectDaqDevice(USBDIO32HSHandle);
    ulReleaseDaqDevice(USB2627Handle);
    ulReleaseDaqDevice(USBDIO32HSHandle);
    USBDIO32HSHandle = USB2627Handle = 0;
    [deviceLock unlock];
}

// Return NO if the device is present and the photodiode is not triggering properly.  YES otherwise.
// The test consists of setting up an AO task to be triggered by the photodiode, asking the visual
// stimulus controller to flast the photodiode trigger, and then seeing whether the AO task ran.

-(BOOL)testPhotodiode;
{
    ScanStatus status;
    TransferStatus xferStatus;
    BOOL workingPhotodiode = NO;

    if (self.visualStimController == nil || !self.visualStimController.photodiodeActive) {
        return YES;
    }
    LLPulseProfile *pulseProfile = [LLPulseProfile profileWithPowerMW:0.0 durationMS:1.0 delayMS:0.0];
    [self setupAOPulse0:pulseProfile pulse1:nil];
    [self.visualStimController flashPhotodiode];
    usleep(kPDTestWaitTimeUS);
    ulAOutScanStatus(USB2627Handle, &status, &xferStatus);
    workingPhotodiode = status == SS_IDLE;
    if (!workingPhotodiode) {
        ulAOutScanStop(USB2627Handle);
    }
    NSLog(@"LLPhotoDiodeTest: test %@", workingPhotodiode ? @"success" : @"failure");
    return workingPhotodiode;
}

- (long)delayForElevationDeg:(float)elevationDeg stimController:(LLVisualStimController *)stimController;
{
    return 0;
}

// UL2627BackgroundDiag.h/.m (drop this in an ObjC .m file)
//#import <Foundation/Foundation.h>
//#include "uldaq.h"

static inline void UL2627_ReportBackgroundActivity(DaqDeviceHandle h, const char *context)
{
    // ---- UL for Linux note: ulGetErrMsg(err, char* buf) fills a caller-provided buffer ----
    char emsg[ERR_MSG_LEN] = {0};

    struct Probe {
        const char* label;
        UlError (*fn)(DaqDeviceHandle, ScanStatus*, TransferStatus*);
    } probes[] = {
        { "AI scan",      ulAInScanStatus   },
        { "AO scan",      ulAOutScanStatus  },
//        { "DIn scan",     ulDInScanStatus   },
//        { "DOut scan",    ulDOutScanStatus  },
//        { "DAQ In scan",  ulDaqInScanStatus },
//        { "Counter scan", ulCInScanStatus   },
    };

    BOOL any = NO;

    for (size_t i = 0; i < sizeof(probes)/sizeof(probes[0]); ++i) {
        ScanStatus s = SS_IDLE;
        TransferStatus ts = {0};
        UlError err = probes[i].fn(h, &s, &ts);
        if (err == ERR_NO_ERROR) {
            if (s == SS_RUNNING) {
                any = YES;
                NSLog(@"[UL2627 %@] %@ is RUNNING (totalCount = %llu, index = %llu)",
                      [NSString stringWithUTF8String:context],
                      [NSString stringWithUTF8String:probes[i].label],
                      (unsigned long long)ts.currentTotalCount,
                      (unsigned long long)ts.currentIndex);
            }
        } else if (err == ERR_BAD_DIG_OPERATION ||
                   err == ERR_BAD_INFO_ITEM     ||
                   err == ERR_CONFIG_NOT_SUPPORTED) {
            // Not supported on this device/subsystem—ignore quietly
        } else {
            ulGetErrMsg(err, emsg);
            NSLog(@"[UL2627 %@] Querying %@ failed: %d (%s)",
                  [NSString stringWithUTF8String:context],
                  [NSString stringWithUTF8String:probes[i].label],
                  err, emsg);
        }
    }

    // USB-2627 has 2 timers; check both.
    for (unsigned t = 0; t < 2; ++t) {
        TmrStatus ts = TMRS_IDLE;
        UlError err = ulTmrPulseOutStatus(h, t, &ts);
        if (err == ERR_NO_ERROR && ts == TMRS_RUNNING) {
            any = YES;
            NSLog(@"[UL2627 %s] Timer %u pulse-out is RUNNING", context, t);
        }
        // Ignore unsupported timer errors
    }

    if (!any) {
        NSLog(@"[UL2627 %s] No background scans or timers appear to be running.", context);
    }
}




@end
