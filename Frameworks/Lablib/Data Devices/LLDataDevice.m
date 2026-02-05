//
// LLDataDevice.m
// Lablib
//
// Copyright 2018-2026 All rights reserved.
//

#import <Lablib/LLDataDevice.h>
#import <Lablib/LLSystemUtil.h>

#define kLLDigitalSleepUS      150

@interface LLDataDevice()

@property (retain) NSMutableArray *AOData;

@end

@implementation LLDataDevice

- (float)AIPeriodMSForChannel:(long)channel;
{
    if (channel >= self.AIPeriodMS.count) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDevice.h" informativeText:[NSString stringWithFormat:
                        @"Requested sample period %ld of %lu for device %@",
                        channel, (unsigned long)self.AIPeriodMS.count, [self name]] terminateAfter:YES];
    }
    return [self.AIPeriodMS[channel] floatValue];
}

- (float)AOPeriodMSForChannel:(long)channel;
{
    if (self.numDeviceAOChannels <= 0) {
        return -1;
    }
    [self validateChannel:channel arrayCount:self.AOPeriodMS.count sampleString:@"DO"];
    return [self.AOPeriodMS[channel] floatValue];
}

- (void)configure;
{
}

- (void)configureAOScan:(long)channel profile:(LLNoiseProfile *)profile meanPowerMW:(float)meanPowerMW
          pulseContrast:(float)pulseContrast outputRateHz:(float)outputRateHz;
{
}

- (NSArray *)deviceAIData;
{
    return nil;
}

- (NSArray *)deviceDIData;
{
    return nil;
}

#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-property-ivar"
- (unsigned long)digitalInputBits;
{
    return 0L;
}
#pragma GCC diagnostic pop

- (void)digitalOutputBits:(unsigned long)bits;
{
}

- (void)digitalOutputBitsOff:(unsigned long)bits;
{
}

- (void)digitalOutputBitsOn:(unsigned long)bits;
{
}

- (void)digitalOutputPairs:(OutputPair *)pairBuffer count:(unsigned short)numPairs;
{
    for (unsigned short pair = 0; pair < numPairs; pair++) {
        [self digitalOutputBits:pairBuffer[pair].code];
        usleep(kLLDigitalSleepUS);
        [self digitalOutputBits:pairBuffer[pair].data];
        usleep(kLLDigitalSleepUS);
    }
}

- (float)DIPeriodMSForChannel:(long)channel;
{
    if (channel >= self.DIPeriodMS.count) {
        if ([[self name] isEqualToString:@"None"]) {
            return(1);
        }
        NSLog(@"LLDataDevice -DIPeriodMSForChannel: Requested channel %ld of %ld channels",
              channel, self.DIPeriodMS.count);
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDevice.h" informativeText:[NSString stringWithFormat:
                @"Requested %lu digital input ticks per ms for channel %ld of device \"%@\"",
                (unsigned long)self.DIPeriodMS.count, channel, [self name]] terminateAfter:YES];
    }
    return [self.DIPeriodMS[channel] floatValue];
}

- (void)disableAIChannels:(NSNumber *)bitPattern;
{
    if (bitPattern.unsignedLongValue >= (0x01 << (self.AIPeriodMS.count + 1))) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDevice.h" informativeText:[NSString stringWithFormat:
                        @"Request to disable non-existent channel for device %@ (only %lu channels)",
                        [self name], (unsigned long)self.AIPeriodMS.count] terminateAfter:YES];
    }
    enabledAIChannels &= ~bitPattern.unsignedLongValue;
}

- (void)disableData;
{
    self.dataEnabled = NO;
}

- (void)disableDevice;
{
    self.deviceEnabled = NO;
}

- (void)enableAIChannel:(unsigned long)channel;
{
    [self enableAIChannels:[NSNumber numberWithUnsignedLong:(0x01 << channel)]];
}

- (void)enableAIChannels:(NSNumber *)bitPattern;
{
    if (bitPattern.unsignedLongValue >= (0x01 << (self.AIPeriodMS.count + 1))) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDevice.h"  informativeText:[NSString stringWithFormat:
                        @"Request to enable non-existent channel for device %@ (only %lu channels)",
                        [self name], (unsigned long)self.AIPeriodMS.count] terminateAfter:YES];
    }
    enabledAIChannels |= bitPattern.unsignedLongValue;
}

- (long)enabledAIChannels;
{
    return enabledAIChannels;
}

- (void)enableData;
{
    self.dataEnabled = YES;
}

- (void)enableDevice;
{
    self.deviceEnabled = YES;
}

- (void)enableDIChannel:(unsigned long)channel;
{
    [self enableDIChannels:[NSNumber numberWithUnsignedLong:(0x01 << channel)]];
}

- (void)enableDIChannels:(NSNumber *)bitPattern;
{
    if (bitPattern.unsignedLongValue >= (0x01 << (self.DIPeriodMS.count + 1))) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDevice.h"  informativeText:[NSString stringWithFormat:
                        @"Request to enable non-existent channel for device %@ (only %lu channels)",
                        [self name], (unsigned long)self.DIPeriodMS.count] terminateAfter:YES];
    }
    enabledDIChannels |= bitPattern.unsignedLongValue;
}

- (long)enabledDIChannels;
{
    return enabledDIChannels;
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        _AOPeriodMS = [[NSMutableArray alloc] init];
        _AIPeriodMS = [[NSMutableArray alloc] init];
        _DIPeriodMS = [[NSMutableArray alloc] init];
        _digitalOutRateHz = kDigitalOutDefaultRateHz;
        _numDeviceAIChannels = _numDeviceDIChannels = _numDeviceAOChannels = 0;
        _deviceEnabled = _dataEnabled = _devicePresent = NO;
        _dataLock = [[NSLock alloc] init];
        _name = @"Unnamed LLDataDevice";
        _services = kAllServices;
    }
    return self;
}

// Create a dictionary with default values for all sample and timestamp channels, and register those defaults.
// Then load current defaults for each of the sample and timestamp channels

- (void)initDataAndDefaultAIPeriodMS:(double)defSampleMS defaultDIMS:(double)defDIMS defaultAOPeriodMS:(double)defAOMS;
{
    long channel;
    float period;
    NSString *keySuffix;

    if (self.name == nil) {
        NSLog(@"LLDataDevice:initDataAndDefaultAIPeriodMS: WARNING: Using a nil name to create keys");
    }
    // First register default values for the sampling and timestamps
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSMutableDictionary *defaultsDict = [[NSMutableDictionary alloc] init];
    NSString *AIKey = [NSString stringWithFormat:@"%@AIPeriodMS", self.name];
    for (channel = 0; channel < self.numDeviceAIChannels; channel++)  {
        keySuffix = [NSString stringWithFormat:@"%1ld", channel];
        [defaultsDict setObject:[NSNumber numberWithDouble:defSampleMS] forKey:[AIKey stringByAppendingString:keySuffix]];
    }
    NSString *AOKey = [NSString stringWithFormat:@"%@AOPeriodMS", self.name];
    for (channel = 0; channel < self.numDeviceAOChannels; channel++)  {
        keySuffix = [NSString stringWithFormat:@"%1ld", channel];
        [defaultsDict setObject:[NSNumber numberWithDouble:defAOMS] forKey:[AOKey stringByAppendingString:keySuffix]];
    }
    NSString *DIKey = [NSString stringWithFormat:@"%@DIPeriodMS", self.name];
    for (channel = 0; channel < self.numDeviceDIChannels; channel++)  {
        keySuffix = [NSString stringWithFormat:@"%02ld", channel];
        [defaultsDict setObject:[NSNumber numberWithDouble:defDIMS]
                                                            forKey:[DIKey stringByAppendingString:keySuffix]];
    }
    [defaultsDict setObject:@0L forKey:[NSString stringWithFormat:@"%@AIEnabled", self.name]];
    [defaultsDict setObject:@0L forKey:[NSString stringWithFormat:@"%@DIEnabled", self.name]];
    [defaultsDict setObject:@0L forKey:[NSString stringWithFormat:@"%@AOEnabled", self.name]];
    [defaults registerDefaults:defaultsDict];

    // Create the data buffers and load the default values{
    self.AIData = [[NSMutableArray alloc] init];
    for (channel = 0; channel < self.numDeviceAIChannels; channel++)  {
        self.AIData[channel] = [[NSMutableData alloc] initWithLength:0];
        keySuffix = [NSString stringWithFormat:@"%1ld", channel];
        period = [defaults floatForKey:[AIKey stringByAppendingString:keySuffix]];
        [self.AIPeriodMS addObject:@(period)];
    }
    for (channel = 0; channel < self.numDeviceAOChannels; channel++)  {
        keySuffix = [NSString stringWithFormat:@"%1ld", channel];
        period = [defaults floatForKey:[AOKey stringByAppendingString:keySuffix]];
        [self.AOPeriodMS addObject:@(period)];
    }
    self.DIData = [[NSMutableArray alloc] init];
    for (channel = 0; channel < self.numDeviceDIChannels; channel++)  {
        self.DIData[channel] = [[NSMutableData alloc] initWithLength:0];
        keySuffix = [NSString stringWithFormat:@"%02ld", channel];
        period = [defaults floatForKey:[DIKey stringByAppendingString:keySuffix]];
        [self.DIPeriodMS addObject:@(period)];
    }
    enabledAIChannels = [defaults integerForKey:[NSString stringWithFormat:@"%@AIEnabled", self.name]];
    enabledDIChannels = [defaults integerForKey:[NSString stringWithFormat:@"%@DIEnabled", self.name]];
}

- (BOOL)logEntry:(NSString *)entryString;
{
    return NO;
}

- (void)rewardMS:(long)rewardMS;
{
}

// Save the sampling and timestamp period values to defaults
- (void)saveConfiguration;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSString *AOKey = [NSString stringWithFormat:@"%@AOPeriodMS", self.name];
    NSString *sampleKey = [NSString stringWithFormat:@"%@AIPeriodMS", self.name];
    NSString *DIKey = [NSString stringWithFormat:@"%@DIPeriodMS", self.name];
    for (long channel = 0; channel < self.numDeviceAIChannels; channel++)  {
        NSString *keySuffix = [NSString stringWithFormat:@"%1ld", channel];
        [defaults setFloat:((NSNumber *)self.AIPeriodMS[channel]).floatValue
                                                    forKey:[sampleKey stringByAppendingString:keySuffix]];
    }
    for (long channel = 0; channel < self.numDeviceDIChannels; channel++)  {
        NSString *keySuffix = [NSString stringWithFormat:@"%02ld", channel];
        [defaults setFloat:((NSNumber *)self.DIPeriodMS[channel]).floatValue
                                                    forKey:[DIKey stringByAppendingString:keySuffix]];
    }
    if (self.numDeviceAOChannels > 0) {
        for (long channel = 0; channel < self.numDeviceAOChannels; channel++)  {
            NSString *keySuffix = [NSString stringWithFormat:@"%02ld", channel];
            [defaults setFloat:((NSNumber *)self.AOPeriodMS[channel]).floatValue
                                                        forKey:[AOKey stringByAppendingString:keySuffix]];
        }
    }
    [defaults setObject:[NSNumber numberWithLong:enabledAIChannels]
                                            forKey:[NSString stringWithFormat:@"%@AIEnabled", self.name]];
    [defaults setObject:[NSNumber numberWithLong:enabledDIChannels]
                                            forKey:[NSString stringWithFormat:@"%@DIEnabled", self.name]];
    [defaults setObject:[NSNumber numberWithLong:enabledAOChannels]
                                            forKey:[NSString stringWithFormat:@"%@AOEnabled", self.name]];
}

- (void)setAOChannel:(long)channel powerTo:(float)powerMW;
{
}

- (void)setAOPowerToMinimum;
{
}

- (void)setAOPowerToMinimumForChannel:(long)channel;
{
}

- (BOOL)setAIPeriodMS:(float)newPeriodMS channel:(long)channel;
{
    [self validateChannel:channel arrayCount:self.AIPeriodMS.count sampleString:@"AI"];
    self.AIPeriodMS[channel] = @(newPeriodMS);
    return YES;
}

// In the current implementation, we force all AO channels to have the same device and period

- (BOOL)setAOPeriodMS:(float)newPeriodMS channel:(long)channel;
{
    if (self.numDeviceAOChannels <= 0) {
        return NO;
    }
    [self validateChannel:channel arrayCount:self.AOPeriodMS.count sampleString:@"AO"];
    for (long c = 0; c < self.AOPeriodMS.count; c++) {
        self.AOPeriodMS[c] = @(newPeriodMS);
    }
    return YES;
}

- (BOOL)setDIPeriodMS:(float)newPeriodMS channel:(long)channel;
{
    [self validateChannel:channel arrayCount:self.DIPeriodMS.count sampleString:@"DI"];
    self.DIPeriodMS[channel] = @(newPeriodMS);
    return YES;
}

- (BOOL)setDITicksPerMS:(long)ticksPerMS channel:(long)channel;
{
    [self validateChannel:channel arrayCount:self.DIPeriodMS.count sampleString:@"DI"];
    self.DIPeriodMS[channel] = [NSNumber numberWithFloat:(1.0 / ticksPerMS)];
    return YES;
}

- (void)setEnabledAIChannels:(long)newChannels;
{
    enabledAIChannels = newChannels;
}

- (void)setEnabledDIChannels:(long)newChannels;
{
    enabledDIChannels = newChannels;
}

- (BOOL)setTimer:(long)timerChannel state:(long)timerState;
{
    return NO;
}

// If the AO device doesn't handle setupAONoise, we need to ensure that there is readable data nevertheless
- (void)setupAONoise:(LLNoiseProfile *)profile channel:(long)channel meanPowerMW:(float)meanPowerMW
                                pulseContrast:(float)pulseContrast outputRateHz:(float)outputRateHz;
{
    [profile makeTrainWithRate:outputRateHz offV:0 onV:0 offMW:0 onMW:0 numChannels:1];
}

- (void)setupAOPulse0:(LLPulseProfile *)pulse0 pulse1:(LLPulseProfile *)pulse1;
{
}

- (void)setupAOPulse0MW:(float)pulse0MW duration0MS:(long)dur0MS delay0MS:(long)delay0MS
               pulse1MW:(float)pulse1MW duration1MS:(long)dur1MS delay1MS:(long)delay1MS;
{
}

- (void)setupAOOptoTrain:(OptoTrainData)optoTrain channel:(long)channel outputRateHz:(float)outputRateHz;
{
}

- (void)setupAOTrain:(PulseTrainData *)pTrain;
{
}

- (BOOL)shouldCreateAnotherDevice;
{
    return NO;
}

- (void)shutter:(ShutterState)state;
{
}

- (void)startDevice;
{
    self.deviceStarted = YES;
}

- (BOOL)startScanOfType:(TaskType)type;
{
    return [self startScanOfType:type allowExtTrigger:YES];
}

- (BOOL)startScanOfType:(TaskType)type allowExtTrigger:(BOOL)allowExtTrigger;
{
    return NO;
}

- (BOOL)stopScanOfType:(TaskType)type;
{
    return NO;
}

- (void)stopDevice;
{
    self.deviceStarted = NO;
}

- (id)taskUsingNoiseProfile:(LLNoiseProfile *)profile meanPowerMW:(float)meanPowerMW {
    return nil;
}

- (id)taskUsingNoiseProfile:(LLNoiseProfile *)profile meanPowerMW:(float)meanPowerMW pulseContrast:(float)pulseContrast {
    return nil;
}

- (id)taskUsingNoiseProfile:(LLNoiseProfile *)profile meanPowerMW:(float)meanPowerMW pulseContrast:(float)pulseContrast outputRateHz:(float)outputRateHz {
    return nil;
}

// Optional method that will be called when Knot is going to terminate.
- (void)terminate;
{
}

- (BOOL)testPhotodiode;
{
    return NO;
}

- (void)updateAOCalibrationForChannel:(long)channel;
{
}

- (void)validateChannel:(long)channel arrayCount:(long)count sampleString:(NSString *)sampleStr;
{
    if (channel >= count) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDevice.h" informativeText:[NSString stringWithFormat:
            @"Attempt to set %@ period for channel %ld of %ld for device %@", sampleStr, channel, count, sampleStr]
            terminateAfter:YES];
    }
}

@end
