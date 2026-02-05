//
// LLNIDAQDataDevice.m
// Lablib
//
// Copyright 2007-2025 All rights reserved.
//
// Recent addresses:
// Port 9990
// B2: http://205.208.22.212  Rig ID: "rig 2"
// 2P: http://205.208.22.233  Rig ID: "rig 2p"
// 2P Mac: 205.208.16.210 and 10.151.100.27 mouseuser

// Digital input bits for timestamps start at P0.0 and work up: 0/1 lever, 2 photodiode, 3 lickspout
// Digital input bits P0.5/6 unused
// Digital input bits PFI15 is used as the photodiode trigger (which must be different than PD timestamp)
// Digital output P0.7 is used for shutter control (2P)
// Trigger signals start at PFI 0-15 are available for digital output
// P1.0 and work up
//
// Pages 9-10 in 6351 manual describe that only P0 can be used for "waveform" (sampled) digital I/O.
// Only PFI 0-15 (ports 1:2) can be used for triggers.  We need one trigger for the PD. We should
// be able to get 16 bits of "static" digital output on "port2/line7, PFI0:14"

@import AppKit;

#import "LLNIDAQDataDevice.h"
#import "LLNIDAQConfigure.h"
#import <Lablib/LLDataDeviceController.h>
#import <Lablib/LLNIDAQTask.h>
#import <Lablib/LLNoiseProfile.h>
#import <Lablib/LLPulseProfile.h>
#import <Lablib/LLPluginController.h>
#import <Lablib/LLPowerCalibrator.h>
#import <Lablib/LLPulseProfile.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLVisualStimController.h>

#define kAIChannels             16
#define kAOChannels             2
#define kAOChannel0Name         @"ao0"
#define kAOChannel1Name         @"ao1"
#define kNIDAQDigitalBits       16
#define kDISamples              1000                    // size of DI buffer
#define kJuiceSampleRateHz      1000.0
#define kLLDOJuiceLine          @"port0/line5"
#define kLLDILines              @"port0/line0:3"
#define kLLDOShutterLine        @"port0/line7"
#define kMinSamples             2
#define kOutputRateHz           10000
#define kPDTestWaitTimeUS       250000
#define kSamplesPerMS           (kOutputRateHz / 1000)
#define kShutterBit             0x1
#define kSocketsRigIDKey        @"LLSocketsRigID"
#define kTimestampRateHz        100
#define kPDiodeTriggerLine      @"PFI15"
#define kUsePhotoDiode          [[NSUserDefaults standardUserDefaults] boolForKey:@"LLUsePhotodiode"]
#define kUSToWait               75000
#define kWaitTimeS              0.100

enum kTimestampEntries {kChannel, kTime};

@interface LLNIDAQDataDevice()

@property (retain) NSMutableData *AI0Data;
@property (retain) NSMutableData *AI1Data;
@property (retain) LLNIDAQTask *analogOutput;       // combines AO0:1 for synchronous output
@property (retain) LLNIDAQConfigure *configurer;
@property unsigned short currentDigitalOutBits;
@property (retain) NSLock *deviceLock;
@property (retain) LLNIDAQTask *digitalJuice;       // digital output bit for controlling the juice solenoid
@property (retain) LLNIDAQTask *digitalOutput;      // digital output word, asynchronous output
@property (retain) LLNIDAQTask *digitalShutter;     // digital output bit for controlling the shutter
@property (retain) LLNIDAQTask *diodeTask;
@property (retain) NSLock *DOLock;                  // lock for digital output tasks
@property BOOL killThread;
@property (retain) LLNIDAQTask *sampledInput;
@property (retain) NSMutableData *timestampArray;

@end

@implementation LLNIDAQDataDevice

void handler(int signal) {
    [[NSApplication sharedApplication] terminate:nil];
}

- (float)AOPeriodMSForChannel:(long)channel;
{
    return 1.0 / kSamplesPerMS;
}

- (void)configure;
{
    [self disableData];
    [self.configurer configure];
    [self saveConfiguration];
}

- (void)dealloc;
{
    [self.deviceLock lock];
    [self setAOPowerToMinimum];
    [self.analogOutput stopTask];
    [self.analogOutput deleteTask];
    [self shutter:kShutterClosed];
    [self.digitalJuice deleteTask];
    [self.digitalOutput deleteTask];
    [self.digitalShutter deleteTask];
    [self.socket close];
    self.socket = nil;
    self.configurer = nil;
    self.DOLock = nil;
    [self.deviceLock unlock];
    self.deviceLock = nil;
}

- (NSArray *)deviceDIData;
{
    NSMutableArray *timestampResults = [[NSMutableArray alloc] init];

    // Lock, copy timestamp data, create new data buffers to continue sampling
    [self.deviceLock lock];
    for (long channel = 0; channel < self.numDeviceDIChannels; channel++) {
        timestampResults[channel] = [NSData dataWithData:self.DIData[channel]];
        ((NSMutableData *)self.DIData[channel]).length = 0;
    }
    [self.deviceLock unlock];
    return timestampResults;
}

- (unsigned long)digitalInputBits;
{
    //    return [self.digitalInput readArray:0.0];
    return 0;
}

// send a bit pattern to the NIDAQ
- (void)digitalOutputBits:(unsigned long)bits;
{
    [self.DOLock lock];
    self.currentDigitalOutBits = bits;
    [self.digitalOutput write:(Float64)self.currentDigitalOutBits autostart:YES timeoutS:0.1];
    [self.DOLock unlock];
}

// turn a set of bits off.  Any bit in argument that is 1 will be set to 0. Others remain unchanged.
- (void)digitalOutputBitsOff:(unsigned long)bits;
{
    [self digitalOutputBits:self.currentDigitalOutBits & ~bits];
}

// turn a set of bits on. Any bit in argument that is 1 will be set to 1. Others remain unchanged.
- (void)digitalOutputBitsOn:(unsigned long)bits;
{
    [self digitalOutputBits:self.currentDigitalOutBits | bits];
}

- (void)disableAIChannels:(NSNumber *)bitPattern;
{
    if (bitPattern.unsignedLongValue >= (0x01 << (self.AIPeriodMS.count + 1))) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLNIDAQDataDevice" informativeText:[NSString stringWithFormat:
            @"Request to disable non-existent channel for device %@ (only %lu channels)",
            [self name], (unsigned long)self.AIPeriodMS.count] terminateAfter:YES];
    }
    enabledAIChannels &= ~bitPattern.unsignedLongValue;
}

- (void)disableData;
{
    if (self.dataEnabled) {                    // toggle from ON to OFF
        values.cumulativeTimeMS = ([LLSystemUtil getTimeS] - monitorStartTimeS) * 1000.0;
        [self.deviceLock lock];
        [self.sampledInput stopSampling];
        [self.deviceLock unlock];
        self.killThread = YES;                                          // wait for polling to stop
        while (pollThread != nil) {
            usleep(100);
        }
        [self readDI];
        values.sequences = 1;
        [self.monitor sequenceValues:values];
        self.deviceEnabled = NO;
        self.dataEnabled = NO;
    }
}
- (void)enableData;
{
    if (!self.dataEnabled) {                               // toggle from OFF to ON
        [self.deviceLock lock];
        if (enabledDIChannels != 0) {                           // DI channels enabled
            monitorStartTimeS = [LLSystemUtil getTimeS];
            self.sampledInput.nextSISampleIndex = 0;            // clear for next read
            signal(SIGKILL, handler);
            signal(SIGQUIT, handler);
            signal(SIGILL, handler);
            signal(SIGABRT, handler);
            signal(SIGSEGV, handler);
            signal(SIGTERM, handler);
            if (pollThread == nil) {
                self.killThread = NO;
                [NSThread detachNewThreadSelector:@selector(pollSamples) toTarget:self withObject:nil];
            }
            else {
                NSLog(@"LLNIDAQDataDevice setDataEnabled: pollThread found running unexpectedly");
            }
            [self.monitor initValues:&values];
            self.deviceEnabled = YES;
            self.dataEnabled = YES;
            [self.sampledInput startSampling];
        }
        [self.deviceLock unlock];
    }
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        _configurer = [[LLNIDAQConfigure alloc] init:self];
        _deviceLock = [[NSLock alloc] init];
        _DOLock = [[NSLock alloc] init];
        _AI0Data = [[NSMutableData alloc] init];    // create new buffers for upcoming data
        _AI1Data = [[NSMutableData alloc] init];
        _timestampArray = [[NSMutableData alloc] init];
        self.name = @"NIDAQ";
        
        if ([[NSUserDefaults standardUserDefaults] boolForKey:kLLUseSocketKey]) {
            self.socket = [[LLSockets alloc] init];
            self.devicePresent = YES;
        }
        _monitor = [[LLNIDAQMonitor alloc] initWithID:@"LLNIDAQ" description:@"LLNIDAQ Monitor"];
        self.numDeviceAIChannels = kAIChannels;
        self.numDeviceAOChannels = kAOChannels;
        self.numDeviceDIChannels = kNIDAQDigitalBits;
        // after we have created the AI, AO and DI devices, initialize them appropriately
        [self initDataAndDefaultAIPeriodMS:5.0 defaultDIMS:1.0 defaultAOPeriodMS:0.1];
        
        _analogOutput = [[LLNIDAQTask alloc] initWithSocket:self.socket];
        [_analogOutput createTaskOfType:kAnalogOutputType];
        [_analogOutput createVoltageChannelWithName:kAOChannel0Name maxVolts:10 minVolts:-10];
        [_analogOutput createVoltageChannelWithName:kAOChannel1Name maxVolts:10 minVolts:-10];
        [self setAOPowerToMinimum];
        
        // create digital output task, with one channel per bit (kludge)
        _digitalOutput = [[LLNIDAQTask alloc] initWithSocket:self.socket];
        [_digitalOutput createTaskOfType:kDigitalOutputType];
        for (long c = 0; c < kNumDOBits; c++) {
            [_digitalOutput createChannelWithName:[NSString stringWithFormat:@"line%ld", kFirstDOLine + c]];
        }        
        // create the digital output tasks that will exclusively control the shutter and juice.  Use output lines
        // that don't get included in the digital output word.
        _digitalShutter = [[LLNIDAQTask alloc] initWithSocket:self.socket type:kDigitalOutputType
                                                  channelName:kLLDOShutterLine];
        [self shutter:kShutterClosed];
        
        _digitalJuice = [[LLNIDAQTask alloc] initWithSocket:self.socket type:kDigitalOutputType channelName:kLLDOJuiceLine];
        
        // create the digital input task that monitors lever, lick, photodiode, etc.
        _sampledInput = [[LLNIDAQTask alloc] initWithSocket:self.socket type:kSampledInputType channelName:kLLDILines];
    }
    return self;
}

- (BOOL)logEntry:(NSString *)entryString;
{
    NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"logEntry", @"command", entryString, @"entry", nil];
    NSMutableDictionary *returnDict = [self.socket writeDictionary:dict];
    if (returnDict == nil) {                        // nothing returned
        return NO;
    }
    return [returnDict[@"success"] boolValue];
}

- (Float64 *)makeRamp:(Float64 *)pT durMS:(long)durMS startV:(float)startV endV:(float)endV;
{
    long sample, numSamples;
    
    numSamples = durMS * kSamplesPerMS;
    if (numSamples < 1) {                                           // don't do anything on non-intervals
        if (endV != startV) {                                       // unless there is a change in voltage
            *pT = endV;
            pT += kAOChannels;                                      // hop over samples for other channels
        }
        return pT;
    }
    
    for (sample = 0; sample < numSamples - 1; sample++) {           // n-1 to ensure final value is exactly endV
        *pT = startV + (sample + 1) * (endV - startV) / numSamples; // n+1 to ensure we start ramp with first value
        pT += kAOChannels;                                          // hop over samples for other channels
    }
    *pT = endV;                                                     // end exactly on endV
    pT += kAOChannels;
    return pT;
}

- (NSArray *)newSampleData;
{
    NSArray *sampleArray;
    
    [self.dataLock lock];
    sampleArray = @[self.AI0Data, self.AI1Data];    // get the data buffers
    self.AI0Data = [[NSMutableData alloc] init];    // create new buffers for upcoming data
    self.AI1Data = [[NSMutableData alloc] init];
    [self.dataLock unlock];
    return sampleArray;
}

- (void)pollSamples
{
    @autoreleasepool {
        pollThread = [NSThread currentThread];
        while (YES) {
            if (self.killThread) {
                pollThread = nil;
                [NSThread exit];
            }
            else {
                [self readDI];
            }
            usleep(20000);                                        // sleep 20 ms
        }
    }
}

// Read timestamp values from the NIDAQ.  They are sent as a continuous stream of timestamps
- (void)readDI;
{
    long channel;
    short time;
    
    if (!self.devicePresent) {
        return;
    }
    [self.deviceLock lock];
    NSArray *newDI = [self.sampledInput readSISamples];         // collect timestamps
   if (newDI.count > 0) {
        for (NSArray *timestamp in newDI) {                     // each timestamp has a channel and time
            channel = ((NSNumber *)timestamp[kChannel]).longValue;
            time = ((NSNumber *)timestamp[kTime]).unsignedShortValue;
            [self.DIData[channel] appendBytes:&time length:sizeof(unsigned short)];
        }
    }
    [self.deviceLock unlock];
}

// THe juice controller hardware (homemade) is inverted logic (1 is off; 0 is on)
- (void)rewardMS:(long)rewardMS;
{
    long numSamples = rewardMS / 1000.0 * kJuiceSampleRateHz + 1;
    if (numSamples < kMinSamples) {
        return;
    }
    Float64 *outArray = malloc(numSamples * sizeof(Float64));
    for (long index = 0; index < numSamples - 1; index++) {
        outArray[index] = 0.0;
    }
    outArray[numSamples - 1] = 1.0;
    [self.DOLock lock];
    [self.digitalJuice configureTimingSampleClockWithRate:kJuiceSampleRateHz mode:@"finite" samplesPerChannel:numSamples];
    [self.digitalJuice configureTriggerDisableStart];        // start output on write/start, not voltage trigger
    [self.digitalJuice writeSamples:outArray numSamples:numSamples autoStart:YES timeoutS:-1];
    [self.digitalJuice waitUntilDone:(rewardMS + 100) / 1000.0];
    [self.digitalJuice stopTask];
    [self.digitalJuice alterState:@"unreserve"];
    [self.DOLock unlock];
    free(outArray);
}

- (float)AIPeriodMSForChannel:(long)channel;
{
    if (channel >= self.AIPeriodMS.count) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLNIDAQDataDevice" informativeText:[NSString stringWithFormat:
                         @"Requested sample period %ld of %lu for device %@",
                         channel, (unsigned long)self.AIPeriodMS.count, [self name]] terminateAfter:YES];
    }
    return [self.AIPeriodMS[channel] floatValue];
}

- (BOOL)setAIPeriodMS:(float)newPeriodMS channel:(long)channel;
{
    if (channel >= self.AIPeriodMS.count) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLNIDAQDataDevice" informativeText:[NSString stringWithFormat:
                 @"Attempt to set sample period %ld of %lu for device %@",
                 channel, (unsigned long)self.AIPeriodMS.count, [self name]] terminateAfter:YES];
    }
    self.AIPeriodMS[channel] = @(newPeriodMS);
    return YES;
}

// NB: We have the AO configured to always output both channels.  We haven't made the effort of tracking the
// most recent output for both channels, so we always set both channels to the same value at the same time.
// This hasn't affected any functionality and we're planning to retire the NIDAQ soon, so it's been left this way.
- (void)setAOChannel:(long)channel powerTo:(float)powerMW;
{
    long sample;
    long numSamples = kMinSamples * kAOChannels;                    // we're configured to write to two channels
    Float64 outputV[kMinSamples * kAOChannels];
    
    LLPowerCalibrator *calibrator = (LLPowerCalibrator *)self.AOCalibrators[channel];
    if (calibrator == nil) {
        return;
    }
    powerMW = [calibrator voltageForMW:powerMW];
    for (sample = 0; sample < numSamples; sample++) {
        outputV[sample] = powerMW;
    }
    [self.analogOutput configureTimingSampleClockWithRate:kOutputRateHz mode:@"finite" samplesPerChannel:kMinSamples];
    [self.analogOutput configureTriggerDisableStart];        // start output on write/start, not voltage trigger
    [self.analogOutput writeSamples:outputV numSamples:kMinSamples * kAOChannels autoStart:YES timeoutS:-1];
    [self.analogOutput waitUntilDone:kWaitTimeS];
    [self.analogOutput stopTask];
    [self.analogOutput alterState:@"unreserve"];
}

- (void)setAOPowerToMinimum;
{
    long sample;
    Float64 *pT, off0V, off1V, train[kMinSamples * kAOChannels];        // min 2 samples per channel
    
    LLPowerCalibrator *calibrator0 = self.AOCalibrators[0];
    LLPowerCalibrator *calibrator1 = self.AOCalibrators[1];
    off0V = [calibrator0 voltageForMW:[calibrator0 minimumMW]];
    off1V = [calibrator1 voltageForMW:[calibrator1 minimumMW]];
    for (sample = 0, pT = train; sample < kMinSamples; sample++) {
        *pT++ = off1V;
        *pT++ = off0V;
    }
    [self.analogOutput configureTimingSampleClockWithRate:kOutputRateHz mode:@"finite" samplesPerChannel:kMinSamples];
    [self.analogOutput configureTriggerDisableStart];        // start output on write/start, not voltage trigger
    [self.analogOutput writeSamples:train numSamples:kMinSamples * kAOChannels autoStart:YES timeoutS:-1];
    [self.analogOutput waitUntilDone:kWaitTimeS];
    [self.analogOutput stopTask];
    [self.analogOutput alterState:@"unreserve"];
}

- (void)setAOPowerToMinimumForChannel:(long)channel;
{
    if (channel < kAOChannels) {
        LLPowerCalibrator *calibrator = (LLPowerCalibrator *)self.AOCalibrators[channel];
        if (calibrator != nil) {
            [self setAOChannel:channel powerTo:calibrator.minimumMW];
        }
    }
}

- (BOOL)setDIPeriodMS:(float)newPeriodMS channel:(long)channel;
{
    return NO;
}

- (BOOL)setTimestampTicksPerMS:(long)newTicksPerMS channel:(long)channel;
{
    return NO;
}

- (void)setupAONoise:(LLNoiseProfile *)profile channel:(long)channel meanPowerMW:(float)meanPowerMW
                                pulseContrast:(float)pulseContrast outputRateHz:(float)outputRateHz;
{
    LLPowerCalibrator *calibrator = (LLPowerCalibrator *)self.AOCalibrators[channel];
    if (calibrator == nil) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLNIDAQDataDevice:setupAONoise:" informativeText:
            [NSString stringWithFormat:@"No calibration available for channel %ld", channel] terminateAfter:YES];
        return;
    }
    float onMW = meanPowerMW + meanPowerMW * pulseContrast;             // adjust for contrast
    float offMW = meanPowerMW - (meanPowerMW - [calibrator minimumMW]) * pulseContrast;
    float offV = [calibrator voltageForMW:offMW];
    float onV = [calibrator voltageForMW:onMW];
    [profile makeTrainWithRate:outputRateHz / 1000.0 offV:offV onV:onV offMW:offMW onMW:onMW numChannels:kAOChannels];
    [self.analogOutput doTrain:(Float64 *)[profile.pulseTrain bytes] numSamples:profile.numTrainSamples
             outputRateHz:outputRateHz digitalTrigger:kUsePhotoDiode triggerChannelName:kPDiodeTriggerLine
             autoStart:kUsePhotoDiode waitTimeS:0.0];
}

- (void)setupAOPulse0:(LLPulseProfile *)pulse0 pulse1:(LLPulseProfile *)pulse1;
{
    if (pulse0 == nil && pulse1 == nil) {
        return;
    }
    long pulse0Samples = pulse0.pulseDurationMS * kSamplesPerMS;
    long pulse1Samples = pulse1.pulseDurationMS * kSamplesPerMS;
    long delay0Samples = pulse0.preDelayMS * kSamplesPerMS;
    long delay1Samples = pulse1.preDelayMS * kSamplesPerMS;
    long numChannelSamples = MAX(pulse0Samples + delay0Samples, pulse1Samples + delay1Samples) + 1;
    if (numChannelSamples <= 1) {                   // do nothing if pulse durations are both zero
        return;
    }
    LLPowerCalibrator *calibrator0 = (LLPowerCalibrator *)self.AOCalibrators[0];
    Float64 pulse0V = [calibrator0 voltageForMW:pulse0.pulsePowerMW];
    Float64 off0V = [calibrator0 voltageForMW:[calibrator0 minimumMW]];
    LLPowerCalibrator *calibrator1 = (LLPowerCalibrator *)self.AOCalibrators[1];
    Float64 pulse1V = [calibrator1 voltageForMW:pulse1.pulsePowerMW];
    Float64 off1V = [calibrator1 voltageForMW:[calibrator1 minimumMW]];
    long numTrainSamples = numChannelSamples * kAOPairChannels;
    Float64 *train = malloc(numTrainSamples * sizeof(Float64));
    Float64 *pT = train;
    long sample;
    for (sample = 0; sample < numChannelSamples - 1; sample++) {
        *pT++ = (sample < delay0Samples) ? off0V : ((sample < delay0Samples + pulse0Samples) ? pulse0V : off0V);
        *pT++ = (sample < delay1Samples) ? off1V : ((sample < delay1Samples + pulse1Samples) ? pulse1V : off1V);
    }
    for ( ; sample < numChannelSamples; sample++) {
        *pT++ = off0V;
        *pT++ = off1V;
    }
    [self.analogOutput doTrain:train numSamples:numTrainSamples outputRateHz:kOutputRateHz digitalTrigger:kUsePhotoDiode
            triggerChannelName:kPDiodeTriggerLine autoStart:kUsePhotoDiode waitTimeS:0.0];
}

- (void)shutter:(ShutterState)state;
{
    switch (state) {
        case kShutterClosed:
            [self.DOLock lock];
            [self.digitalShutter write:(Float64)0 autostart:YES timeoutS:0.25];
            [self.digitalShutter waitUntilDone:0.25];
            [self.DOLock unlock];
            break;
        case kShutterOpen:
            [self.DOLock lock];
            [self.digitalShutter write:(Float64)1 autostart:YES timeoutS:0.25];
            [self.digitalShutter waitUntilDone:0.25];
            [self.DOLock unlock];
            break;
        default:
            break;
    }
}

- (BOOL)startScanOfType:(TaskType)type;
{
    switch (type) {
        case kAnalogOutputType:
            if (!kUsePhotoDiode) {
                return [self.analogOutput startTask];
            }
            else {
                return NO;
            }
            break;
        default:
            break;
    }
    return NO;
}

- (BOOL)stopScanOfType:(TaskType)type;
{
    BOOL result;
    switch (type) {
        case kAnalogOutputType:
            result = [self.analogOutput stopTask];
            [self.analogOutput alterState:@"unreserve"];
            return result;
            break;
        default:
            break;
    }
    return NO;
}

// Return NO if the NIDAQ is present and the photodiode is not triggering properly.  YES otherwise.
// The test consists of setting up an AO task to be triggered by the photodiode, asking the visual
// stimulus controller to flast the photodiode trigger, and then seeing whether the AO task ran.

-(BOOL)testPhotodiode;
{
    BOOL workingPhotodiode;

    if (self.socket == nil || self.visualStimController == nil || !self.visualStimController.photodiodeActive) {
        NSLog(@"LLNIDAQDevice:testPhotodiode photodiode not functional");
        return YES;
    }
    LLPulseProfile *pulseProfile = [LLPulseProfile profileWithPowerMW:0.0 durationMS:1.0 delayMS:0.0];
    [self setupAOPulse0:pulseProfile pulse1:nil];
    usleep(kUSToWait);
    if ([self.analogOutput isDone]) {
        [self setupAOPulse0:pulseProfile pulse1:nil];
    }
    [self.visualStimController flashPhotodiode];
    usleep(kPDTestWaitTimeUS);
    workingPhotodiode = [self.analogOutput isDone];
    if (!workingPhotodiode) {
        [self.analogOutput stopTask];
    }
    else {
        NSLog(@"LLNIDAQDevice:testPhotodiode photodiode working");
    }
    [self.analogOutput alterState:@"unreserve"];
    return workingPhotodiode;
}

@end
