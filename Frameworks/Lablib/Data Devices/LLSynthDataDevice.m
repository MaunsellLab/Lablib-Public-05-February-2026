//
// LLSynthDataDevice.m
// Lablib
//
// Copyright 2005-2026. All rights reserved.
//
/*
Although in principle we could have independent sampling rates and many channels,
this device is restricted to only two channels (x and y eye position) and they 
are yoked to a single sampling rate
*/

#import <Lablib/LLSynthDataDevice.h>
#import <Lablib/LLSynthDataSettings.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLSynthSaccade.h>

typedef enum {kXChannel = 0, kYChannel, kRXChannel, kRYChannel, kRPChannel, kLXChannel, kLYChannel, kLPChannel} LLChannel;
typedef enum {kLLDigitalOutMode = 0, kLLTimestampMode} LLSynthLeverMode;

#define kRespJitter 0.50
#define kUnitsPerDeg 500.0

#define kLLSynthActiveSpikeChannelsKey  @"LLSynthActiveSpikeChannels"
#define kLLSynthEyeBreakKey             @"LLSynthEyeBreak"
#define kLLSynthEyeIgnoreKey            @"LLSynthEyeIgnore"
#define kLLSynthEyeIntervalKey          @"LLSynthEyeInterval"
#define kLLSynthEyeNoiseKey             @"LLSynthEyeNoise"
#define kLLSynthLeverBitKey             @"LLSynthLeverBit"
#define kLLSynthLeverLatencyKey         @"LLSynthLeverLatency"
#define kLLSynthLeverIgnoreKey          @"LLSynthLeverIgnore"
#define kLLSynthLeverDownKey            @"LLSynthLeverDown"
#define kLLSynthLeverModeKey            @"LLSynthLeverMode"
#define kLLSynthLeverUpKey              @"LLSynthLeverUp"
#define kLLSynthLickBitKey              @"LLSynthLickBit"
#define kLLSynthLickLatencyKey          @"LLSynthLickLatency"
#define kLLSynthLickIgnoreKey           @"LLSynthLickIgnore"
#define kLLSynthLickNumKey              @"LLSynthLickNum"
#define kLLSynthLickSpontRateKey        @"LLSynthLickSpontRate"
#define kLLSynthLM11Key                 @"LLSynthLM11"
#define kLLSynthLM12Key                 @"LLSynthLM12"
#define kLLSynthLM21Key                 @"LLSynthLM21"
#define kLLSynthLM22Key                 @"LLSynthLM22"
#define kLLSynthLTXKey                  @"LLSynthLTX"
#define kLLSynthLTYKey                  @"LLSynthLTY"
#define kLLSynthRM11Key                 @"LLSynthRM11"
#define kLLSynthRM12Key                 @"LLSynthRM12"
#define kLLSynthRM21Key                 @"LLSynthRM21"
#define kLLSynthRM22Key                 @"LLSynthRM22"
#define kLLSynthRTXKey                  @"LLSynthRTX"
#define kLLSynthRTYKey                  @"LLSynthRTY"
#define kLLSynthSpikesRandomKey         @"LLSynthSpikesRandom"
#define kLLSynthVBLKey                  @"LLSynthVBL"
#define kLLSynthVBLRateKey              @"LLSynthVBLRate"

@interface LLSynthDataDevice()

@property NSArray           *activeSpikes;
@property NSPoint           eyeTargetDeg;
@property double            lastLickTimeS;
@property double            lastSpontLickCheckTimeS;
@property BOOL              leverDown;
@property double            nextLickTimeS;
@property LLSynthBinocSaccade *saccade;

@end

BOOL randomSpikes;
long eyeIgnore, leverDownBit, leverIgnore, leverMode, leverUpBit, lickIgnore, lickStartBit, lickEndBit, numLicks,
    VBLBit, VBLChannel;
float eyeIntervalS, leverLatencyS, lickLatencyS, spontBreaksPerS, spontLicksPerMS, spontLeverUpPerS,
    spontLeverDownPerS, VBLRateHz;
NSUserDefaults    *defaults;

@implementation LLSynthDataDevice
{
    NSAffineTransform   *degToUnits[kEyes];
    NSPoint             eyePosition[kEyes];
    BOOL                eyeTargetPresent;
    double              lastLeverDownTimeS;
    double              lastLeverUpTimeS;
    double              lastSpikeTimeS[kLLSynthDigitalBits];
    long                lastSpontBreakCheckTimeS;
    double              lastSpontDownCheckTimeS;
    double              lastSpontUpCheckTimeS;
    double              leverDownTimeS;
    double              leverUpTimeS;
    double              nextLeverTimeS;
    double              nextRateTimeS[kLLSynthDigitalBits];
    double              nextSaccadeTimeS;
    double              nextSampleTimeS;
    double              nextSpikeRateHz[kLLSynthDigitalBits];
    double              nextSpikeTimeS[kLLSynthDigitalBits];    // next time for periodic spike
    double              nextVBLTimeS;                           // next time for a vertical blank timestamp
    NSPoint             offsetDeg;
    double              spikeRateHz[kLLSynthDigitalBits];
    LLSynthDataSettings *synthSettings;
    double              timestampRefS;
    NSAffineTransformStruct transform[kEyes];
}

-  (BOOL)checkSpikeRateChange:(double)timeNowS;
{
    BOOL change = NO;
    for (long c = 0; c < kLLSynthDigitalBits; c++) {
        if (nextRateTimeS[c] <= 0 || timeNowS < nextRateTimeS[c]) {
            continue;
        }
        spikeRateHz[c] = nextSpikeRateHz[c];
        if (spikeRateHz[c] <= 0) {
            nextSpikeTimeS[c] = 1e100;
        }
        else {
            nextSpikeTimeS[c] = nextRateTimeS[c] + 1.0 / spikeRateHz[c];
        }
        nextRateTimeS[c] = -1;
        change = YES;
    }
    return change;
}

-  (BOOL)checkSpikeRateChangeForChannel:(long)c
{
    double timeNowS = [LLSystemUtil getTimeS];
    if (nextRateTimeS[c] <= 0 || timeNowS < nextRateTimeS[c]) {
        return NO;
    }
    spikeRateHz[c] = nextSpikeRateHz[c];
    if (spikeRateHz[c] <= 0) {
        nextSpikeTimeS[c] = 1e100;
    }
    else {
        nextSpikeTimeS[c] = nextRateTimeS[c] + 1.0 / spikeRateHz[c];
    }
    nextRateTimeS[c] = -1;
    return YES;
}

- (void)configure;
{
    if (synthSettings == nil) {
        synthSettings = [[LLSynthDataSettings alloc] init];
    }
    [synthSettings runPanel];
    [self saveConfiguration];
    [self loadAffineTransforms];
    _activeSpikes = [defaults arrayForKey:kLLSynthActiveSpikeChannelsKey];
}

// We only return data for two channels: x and y eye position.  They can be
// linked to any of the synthetic AD channels.  The returned array contains
// one entry for each of the active channels

- (NSArray *)deviceAIData;
{
    short sample, eyeIndex;
    double timeNowS;
    NSSize fixNoiseEye;
    DeviceADData theSample;                             // struct for holding a sample
    NSArray *sampleArray;
    NSMutableData *xData, *yData, *eyePData[kEyes], *eyeXData[kEyes], *eyeYData[kEyes];
    
    static short pupilValue = 3750.0;
    static short pupilNoise = 0;
    static long pupilCount = 0;
    static double lastFixNoiseReadS = 0;                // reading fixNoiseDeg is very slow re everything else
    static double fixNoiseDeg;
    
    if (!self.dataEnabled) {                            // no data being collected
        return nil;
    }
    timeNowS = [LLSystemUtil getTimeS];
    if (timeNowS - lastFixNoiseReadS > 15.0) {
        fixNoiseDeg = [defaults floatForKey:kLLSynthEyeNoiseKey];
        lastFixNoiseReadS = timeNowS;
    }
    // Pick up all the data available from both channels and store them in NSData objects
    [self.dataLock lock];
    
    // Check whether we've been delayed excessively (e.g., by debugging)
    if (timeNowS - nextSampleTimeS > 0.200) {
        nextSampleTimeS = timeNowS - 0.200;
    }
    xData = [NSMutableData dataWithLength:0];
    yData = [NSMutableData dataWithLength:0];
    for (eyeIndex = kLeftEye; eyeIndex < kEyes; eyeIndex++) {
        eyeXData[eyeIndex] = [NSMutableData dataWithLength:0];
        eyeYData[eyeIndex] = [NSMutableData dataWithLength:0];
        eyePData[eyeIndex] = [NSMutableData dataWithLength:0];
    }
    theSample.device = self.deviceIndex;
    while (timeNowS >= nextSampleTimeS) {
        [self updateEyePositions:nextSampleTimeS];
        if ((++pupilCount % 100) == 0) {
            pupilNoise = (rand() % 2500);
        }
        for (eyeIndex = kLeftEye; eyeIndex < kEyes; eyeIndex++) {
            fixNoiseEye = [degToUnits[eyeIndex] transformSize:NSMakeSize(fixNoiseDeg, fixNoiseDeg)];
            if (fixNoiseEye.width != 0) {
                fixNoiseEye.width = (rand() % (long)fixNoiseEye.width) - fixNoiseEye.width / 2;
            }
            if (fixNoiseEye.height != 0) {
                fixNoiseEye.height = (rand() % (long)fixNoiseEye.height) - fixNoiseEye.height / 2;
            }
            sample = MIN(SHRT_MAX, MAX(SHRT_MIN, eyePosition[eyeIndex].x + fixNoiseEye.width));
            if (eyeIndex == kLeftEye) {
                [xData appendBytes:&sample length:sizeof(sample)];
            }
            [eyeXData[eyeIndex] appendBytes:&sample length:sizeof(sample)];
            sample = MIN(SHRT_MAX, MAX(SHRT_MIN, eyePosition[eyeIndex].y + fixNoiseEye.height));
            if (eyeIndex == kLeftEye) {
                [yData appendBytes:&sample length:sizeof(sample)];
            }
            [eyeYData[eyeIndex] appendBytes:&sample length:sizeof(sample)];
            
            pupilValue += 0.02 * (2500 + pupilNoise - pupilValue);
            sample = MIN(SHRT_MAX, MAX(SHRT_MIN, 2500 + pupilValue));
            [eyePData[eyeIndex] appendBytes:&sample length:sizeof(pupilValue)];
        }
        nextSampleTimeS += [self.AIPeriodMS[0] floatValue] / 1000.0;
    }

    // Lock, copy pointers to the sample data, create new data buffers to continue sampling, the unlock

    sampleArray = @[eyeXData[kRightEye], eyeYData[kRightEye], eyePData[kRightEye], eyeXData[kLeftEye],
                                                    eyeYData[kLeftEye], eyePData[kLeftEye]];
    [self.dataLock unlock];
    return sampleArray;
}

- (NSArray *)deviceDIData;
{
    long channel;
    NSMutableData *channelData;
    NSMutableArray *timestampResults;

    if (!self.dataEnabled) {                                // do nothing if data is not enabled
        return nil;
    }
    if (enabledDIChannels == 0) {                           // do nothing if no channels are enabled
        double timeNowS = [LLSystemUtil getTimeS];
        nextVBLTimeS = timeNowS;
        for (long c = 0; c < kLLSynthDigitalBits; c++) {
            nextSpikeTimeS[c] = lastSpikeTimeS[c] = timeNowS;
        }
        return nil;
    }
    [self leverData];                                       // synthesize lever movements
    [self lickData];                                        // synthesize licks
    [self spikeData];                                       // synthesize spikes
    [self VBLData];                                         // synthesize VBLs
    timestampResults = [[NSMutableArray alloc] init];
    [self.dataLock lock];
    for (channel = 0; channel < self.DIData.count; channel++) {
        channelData = self.DIData[channel];
        timestampResults[channel] = [[NSData alloc] initWithData:channelData];
        [channelData setLength:0];
    }
    [self.dataLock unlock];
    return timestampResults;
}

- (unsigned long)digitalInputBits;
{
    double timeNow, noChangeProb, deltaS;
    long leverBit;
    
    if (leverMode != kLLDigitalOutMode) {
        return 0x0000;
    }
    if ((leverBit = leverDownBit) < 0) {
        return 0x0000;
    }
    leverBit = (0x1 << leverBit);
    timeNow = [LLSystemUtil getTimeS];

    // Time to put the lever down
    if (leverDownTimeS > 0 && timeNow > leverDownTimeS && !(self.digitalInputBits & leverBit)) {
        self.digitalInputBits |= leverBit;
        lastLeverDownTimeS = leverDownTimeS;
        leverDownTimeS = lastSpontUpCheckTimeS = 0;
    }
    
    // Time to put the lever up
    if (leverUpTimeS > 0 && timeNow > leverUpTimeS && (self.digitalInputBits & leverBit)) {
        self.digitalInputBits &= ~leverBit;
        lastLeverUpTimeS = leverUpTimeS;
        leverUpTimeS = lastSpontDownCheckTimeS = 0;
   }

    // Spontaneous lever up?
    if (self.digitalInputBits & leverBit) {
        if (spontLeverUpPerS > 0 && lastSpontUpCheckTimeS > 0) {
            deltaS = timeNow - lastSpontUpCheckTimeS;
            noChangeProb = exp(deltaS * log(1.0 - spontLeverUpPerS)); 
            if ((rand() % 1000) > noChangeProb * 1000.0) {
                self.digitalInputBits &= ~leverBit;
                lastLeverUpTimeS = lastSpontDownCheckTimeS = timeNow;
            }
        }
        lastSpontUpCheckTimeS = timeNow;
    }
    
    // Spontaneous lever down?
    else {
        if (spontLeverDownPerS > 0 && lastSpontDownCheckTimeS > 0) {
            deltaS = timeNow - lastSpontDownCheckTimeS;
            noChangeProb = exp(deltaS * log(1.0 - spontLeverDownPerS)); 
            if ((rand() % 1000) > noChangeProb * 1000.0) {
                self.digitalInputBits |= leverBit;
                lastLeverDownTimeS = lastSpontUpCheckTimeS = timeNow;
            }
        }
        lastSpontDownCheckTimeS = timeNow;
    }
    return self.digitalInputBits;
}

- (void)doLeverDown;
{
  
    if ((rand() % 1000) > leverIgnore * 1000.0) {
        float randomLatencyS = (leverLatencyS + ((rand() % 1000) * kRespJitter * leverLatencyS) /
                                1000.0);
        leverDownTimeS = [LLSystemUtil getTimeS] + randomLatencyS;
        leverUpTimeS = 0;
    }
}

- (void)doLeverUp;
{
    float randomLatencyS;
    
    if ((rand() % 1000) > leverIgnore * 1000.0) {
        randomLatencyS = (leverLatencyS + ((rand() % 1000) * kRespJitter * leverLatencyS) / 1000.0);
        leverUpTimeS = [LLSystemUtil getTimeS] + randomLatencyS;
        leverDownTimeS = 0;
   }
}

- (void)doLick;
{
    if ((rand() % 1000) > lickIgnore * 1000.0) {
        float randomLatencyS = (lickLatencyS + ((rand() % 1000) * kRespJitter * lickLatencyS) / 1000.0);
        self.nextLickTimeS = [LLSystemUtil getTimeS] + randomLatencyS;
   }
}

- (void)enableData;
{
    if (!self.dataEnabled) {
        double timeNowS = [LLSystemUtil getTimeS];
        nextLeverTimeS = nextSampleTimeS = nextVBLTimeS = timestampRefS = timeNowS;
        for (long c = 0; c < kLLSynthDigitalBits; c++) {
            nextSpikeTimeS[c] = lastSpikeTimeS[c] = timeNowS;
        }
        eyeIgnore = [defaults floatForKey:kLLSynthEyeIgnoreKey];
        eyeIntervalS = [defaults floatForKey:kLLSynthEyeIntervalKey] / 1000.0;
        leverDownBit = [defaults integerForKey:kLLSynthLeverBitKey];
        leverUpBit = leverDownBit + 8;
        leverMode = [defaults integerForKey:kLLSynthLeverModeKey];
        leverIgnore = [defaults integerForKey:kLLSynthLeverIgnoreKey];
        leverLatencyS = [defaults integerForKey:kLLSynthLeverLatencyKey] / 1000.0;
        lickIgnore = [defaults integerForKey:kLLSynthLickIgnoreKey];
        lickLatencyS = [defaults integerForKey:kLLSynthLickLatencyKey] / 1000.0;
        lickStartBit = [defaults integerForKey:kLLSynthLickBitKey];
        lickEndBit = lickStartBit + 8;
        numLicks = [defaults integerForKey:kLLSynthLickNumKey];
        randomSpikes = [defaults boolForKey:kLLSynthSpikesRandomKey];
        spontBreaksPerS = [defaults floatForKey:kLLSynthEyeBreakKey];
        spontLeverUpPerS = [defaults floatForKey:kLLSynthLeverUpKey];
        spontLeverDownPerS = [defaults floatForKey:kLLSynthLeverDownKey];
        spontLicksPerMS = [defaults floatForKey:kLLSynthLickSpontRateKey] / 1000.0;
        VBLBit = [defaults integerForKey:kLLSynthVBLKey];
        VBLChannel = [defaults integerForKey:kLLSynthVBLKey];
        VBLRateHz = [defaults floatForKey:kLLSynthVBLRateKey];
        self.dataEnabled = YES;
    }
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        self.devicePresent = YES;
        self.services = kAllServices & ~(kAOScan & kDOScan);
        self.name = @"Synthetic";
        defaults = [NSUserDefaults standardUserDefaults];
        _activeSpikes = [defaults arrayForKey:kLLSynthActiveSpikeChannelsKey];
        offsetDeg.x = offsetDeg.y = 0.0;
        _nextLickTimeS = 0.0;
        for (long c = 0; c < kLLSynthDigitalBits; c++) {
            spikeRateHz[c] = 0.0;
        }
        degToUnits[kLeftEye] = [[NSAffineTransform alloc] init];
        degToUnits[kRightEye] = [[NSAffineTransform alloc] init];
        NSString *defaultsPath = [[NSBundle bundleForClass:[LLSynthDataDevice class]]
                                 pathForResource:@"LLSynthDataDevice" ofType:@"plist"];
        NSDictionary *defaultsDict = [NSDictionary dictionaryWithContentsOfFile:defaultsPath];
        [defaults registerDefaults:defaultsDict];
        [self loadAffineTransforms];
        self.numDeviceAIChannels = kLLSynthAIChannels;
        self.numDeviceAOChannels = 0;
        self.numDeviceDIChannels = kLLSynthDigitalBits;
        [self initDataAndDefaultAIPeriodMS:kLLSynthAIPeriodMS defaultDIMS:kLLSynthDIPeriodMS
                                                                    defaultAOPeriodMS:kLLSynthAOPeriodMS];
    }
    return self;
}

- (void)keyDown:(CGKeyCode)theCode;
{
  CGEventSourceRef sourceRef = CGEventSourceCreate(kCGEventSourceStateHIDSystemState);
  CGEventRef keyDownCmd = CGEventCreateKeyboardEvent(sourceRef, theCode, true);
  CGEventRef keyUpCmd = CGEventCreateKeyboardEvent(sourceRef, theCode, false);
  CGEventTapLocation loc = kCGHIDEventTap; // kCGSessionEventTap also works
  CGEventPost(loc, keyDownCmd);
  CGEventPost(loc, keyUpCmd);
  CFRelease(keyDownCmd);
  CFRelease(keyUpCmd);
  CFRelease(sourceRef);
}

// Create timestamps to mark lever ups and downs.  We only ever create one up or one down on each call
- (void)leverData;
{
    if (leverMode != kLLTimestampMode || leverDownBit < 0) {
        return;
    }
    double timeNowS = [LLSystemUtil getTimeS];
    long ticksPerS = (1000.0 / [self.DIPeriodMS[leverDownBit] longValue]);
    short timestamp = (timeNowS - timestampRefS) * ticksPerS;
    self.DIData[leverUpBit] = [NSMutableData dataWithLength:0];

    // Time to put the lever down
    if (leverDownTimeS > 0 && timeNowS > leverDownTimeS && !self.leverDown) {
        lastLeverDownTimeS = leverDownTimeS;
        leverDownTimeS = lastSpontUpCheckTimeS = 0;
        self.leverDown = YES;
        self.DIData[leverDownBit] = [NSMutableData dataWithBytes:&timestamp length:sizeof(short)];
        return;
    }
    
    // Time to put the lever up
    if (leverUpTimeS > 0 && timeNowS > leverUpTimeS && self.leverDown) {
        lastLeverUpTimeS = leverUpTimeS;
        leverUpTimeS = lastSpontDownCheckTimeS = 0;
        self.leverDown = NO;
        self.DIData[leverUpBit] = [NSMutableData dataWithBytes:&timestamp length:sizeof(short)];
        return;
   }

    // Spontaneous lever up?
    if (self.leverDown) {
        if (spontLeverUpPerS > 0 && lastSpontUpCheckTimeS > 0) {
            double deltaS = timeNowS - lastSpontUpCheckTimeS;
            double noChangeProb = exp(deltaS * log(1.0 - spontLeverUpPerS));
            if ((rand() % 1000) > noChangeProb * 1000.0) {
                lastLeverUpTimeS = lastSpontDownCheckTimeS = timeNowS;
                self.leverDown = NO;
                self.DIData[leverUpBit] = [NSMutableData dataWithBytes:&timestamp length:sizeof(short)];
            }
        }
        lastSpontUpCheckTimeS = timeNowS;
    }
    
    // Spontaneous lever down?
    else {
        if (spontLeverDownPerS > 0 && lastSpontDownCheckTimeS > 0) {
            double deltaS = timeNowS - lastSpontDownCheckTimeS;
            double noChangeProb = exp(deltaS * log(1.0 - spontLeverDownPerS));
            if ((rand() % 1000) > noChangeProb * 1000.0) {
                lastLeverDownTimeS = lastSpontUpCheckTimeS = timeNowS;
                self.leverDown = YES;
                self.DIData[leverDownBit] = [NSMutableData dataWithBytes:&timestamp length:sizeof(short)];
            }
        }
        lastSpontDownCheckTimeS = timeNowS;
    }
}

- (long)leverLatencyMS;
{
    return [defaults integerForKey:kLLSynthLeverLatencyKey];
}

// Create timestamps to mark licks

- (void)lickData;
{
    if (lickStartBit < 0) {
        return;
    }
    double timeNowS = [LLSystemUtil getTimeS];
    long ticksPerS = (1000.0 / [self.DIPeriodMS[lickStartBit] longValue]);
    short timestamp = (timeNowS - timestampRefS) * ticksPerS;

    // Time to give a lick response
    if (self.nextLickTimeS > 0 && timeNowS > self.nextLickTimeS) {
        self.lastLickTimeS = self.nextLickTimeS;
        self.nextLickTimeS = 0;
        self.lastSpontLickCheckTimeS = timeNowS;
        short *timestamps = malloc(numLicks * sizeof(short));
        for (long index = 0; index < numLicks; index++) {           // make the lick starts
            timestamps[index] = timestamp;
            timestamp += 0.050 * ticksPerS;
        }
        self.DIData[lickStartBit] = [NSMutableData dataWithBytes:timestamps length:numLicks * sizeof(short)];
        for (long index = 0; index < numLicks; index++) {           // make the lick ends
            timestamps[index] += 0.025 * ticksPerS;
        }
        self.DIData[lickEndBit] = [NSMutableData dataWithBytes:timestamps length:numLicks * sizeof(short)];
        free(timestamps);
    }
    // Spontaneous lick?
    else {
        if (spontLicksPerMS > 0 && self.lastSpontLickCheckTimeS > 0) {
            double deltaMS = (timeNowS - self.lastSpontLickCheckTimeS) * 1000.0;
            double noChangeProb = exp(deltaMS * log(1.0 - spontLicksPerMS));
            if ((rand() % 1000) > noChangeProb * 1000.0) {
                self.lastLickTimeS = timeNowS;
                self.DIData[lickStartBit] = [NSMutableData dataWithBytes:&timestamp length:sizeof(short)];
                timestamp += 0.025 * ticksPerS;
                self.DIData[lickEndBit] = [NSMutableData dataWithBytes:&timestamp length:sizeof(short)];
            }
            else {
                self.DIData[lickStartBit] = [NSMutableData dataWithLength:0];
                self.DIData[lickEndBit] = [NSMutableData dataWithLength:0];
            }
        }
        self.lastSpontLickCheckTimeS = timeNowS;
    }
}

- (long)lickLatencyMS;
{
    return [defaults integerForKey:kLLSynthLickLatencyKey];
}

// Load the NSAffineTransform with its transform.  The values are stored as unitsToDeg, for compatibility with
// the transform used for calibration.  But here was are going to use it only for degToUnits, so we invert it
// after it is loaded. 

- (void)loadAffineTransforms;
{
    transform[kLeftEye].m11 = [defaults floatForKey:kLLSynthLM11Key];
    transform[kLeftEye].m12 = [defaults floatForKey:kLLSynthLM12Key];
    transform[kLeftEye].m21 = [defaults floatForKey:kLLSynthLM21Key];
    transform[kLeftEye].m22 = [defaults floatForKey:kLLSynthLM22Key];
    transform[kLeftEye].tX = [defaults floatForKey:kLLSynthLTXKey];
    transform[kLeftEye].tY = [defaults floatForKey:kLLSynthLTYKey];
    degToUnits[kLeftEye].transformStruct = transform[kLeftEye];
    [degToUnits[kLeftEye] invert];
    
    transform[kRightEye].m11 = [defaults floatForKey:kLLSynthRM11Key];
    transform[kRightEye].m12 = [defaults floatForKey:kLLSynthRM12Key];
    transform[kRightEye].m21 = [defaults floatForKey:kLLSynthRM21Key];
    transform[kRightEye].m22 = [defaults floatForKey:kLLSynthRM22Key];
    transform[kRightEye].tX = [defaults floatForKey:kLLSynthRTXKey];
    transform[kRightEye].tY = [defaults floatForKey:kLLSynthRTYKey];
    degToUnits[kRightEye].transformStruct = transform[kRightEye];
    [degToUnits[kRightEye] invert];
}

- (void)putSpikesForChannel:(long)channelNum rateHz:(float)rateHz startTimeMS:(long)startMS durationMS:(long)durMS;
{
    if (channelNum >= self.activeSpikes.count) {
        return;
    }
    double targetSpikeCount = durMS * rateHz / 1000.0;
    long numSpikes = floor(targetSpikeCount);
    if (((long)(targetSpikeCount * 1000) % 1000) > (rand() % 1000)) {
        numSpikes++;
    }
    for (long sIndex = 0; sIndex < numSpikes; sIndex++) {
        short timestamp = (rand() % durMS) + startMS;
        [self.DIData[[self.activeSpikes[channelNum] intValue]] appendBytes:&timestamp length:sizeof(short)];
    }
}

// Force an immediate saccade to a target
- (void)saccadeToEyeTarget:(NSPoint)target;
{
    // abort any on-going saccade
    if (self.saccade != nil) {
        self.saccade = nil;
    }
    self.eyeTargetDeg = target;
    eyeTargetPresent = YES;
    double timeNowS = [LLSystemUtil getTimeS];
    nextSaccadeTimeS = timeNowS - 0.001;
    [self updateEyePositions:timeNowS];
}

- (void)setEyeTargetOff;
{
    eyeTargetPresent = NO;
}

- (void)setEyeTargetOn:(NSPoint)target;
{
    if (rand() % 1000 > eyeIgnore * 1000.0) {
        self.eyeTargetDeg = target;
        eyeTargetPresent = YES;
    }
}

- (void)setLeverLatencyMS:(long)leverLatencyMS;
{
    [defaults setInteger:leverLatencyMS forKey:kLLSynthLeverLatencyKey];
}

- (void)setLickLatencyMS:(long)lickLatencyMS;
{
    [defaults setInteger:lickLatencyMS forKey:kLLSynthLickLatencyKey];
}

- (void)setNextSaccadeTimeS:(double)nextTimeS;
{
    nextSaccadeTimeS = nextTimeS;
}

// The offsetDeg is applied after all transforms are made.  This is useful for keeping
// the synthetic eye positions aligned with different fixation offsets.
- (void)setOffsetDeg:(NSPoint)newOffset;
{
    offsetDeg = newOffset;
}

// We can change the sample period, but all sample channels must have the sample sample period

- (BOOL)setAIPeriodMS:(float)newPeriodMS channel:(long)channel;
{
    if (channel >= self.AIPeriodMS.count) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDevice.h" informativeText:
        [NSString stringWithFormat:@"Attempt to set sample period %ld of %lu for device %@",
                        channel, (unsigned long)self.AIPeriodMS.count, [self name]] terminateAfter:YES];
    }
    [self.AIPeriodMS removeAllObjects];
    for (channel = 0; channel < kLLSynthAIChannels; channel++) {
        [self.AIPeriodMS addObject:@(newPeriodMS)];
    }
    return YES;
}

- (void)setSpikePeriodic;
{
    [defaults setBool:NO forKey:kLLSynthSpikesRandomKey];
}

- (void)setSpikeRandom;
{
    [defaults setBool:YES forKey:kLLSynthSpikesRandomKey];
}

// Set a spike rate change now across all active channels
- (void)setSpikeRateHz:(double)rate;
{
    [self setSpikeRateHz:rate atTime:[LLSystemUtil getTimeS] channel:-1];
}

// Set a spike rate change at a future time across all active channels
- (void)setSpikeRateHz:(double)rate atTime:(double)changeTimeS;
{
    [self setSpikeRateHz:rate atTime:changeTimeS channel:-1];
}

// Set a spike rate change now for a particular channel
- (void)setSpikeRateHz:(double)rate channel:(long)activeChannel;
{
    [self setSpikeRateHz:rate atTime:[LLSystemUtil getTimeS] channel:activeChannel];
}

// Set spike rates.  Note that the channels here refer to active channels, not hardware channels

- (void)setSpikeRateHz:(double)rate atTime:(double)changeTimeS channel:(long)activeChannel;
{
    if (activeChannel < 0) {
        for (long c = 0; c < self.activeSpikes.count; c++) {
            long channelNum = [self.activeSpikes[c] intValue];
            nextSpikeRateHz[channelNum] = rate;
            nextRateTimeS[channelNum] = changeTimeS;
            nextSpikeTimeS[channelNum] = MIN(nextSpikeTimeS[c], changeTimeS + 1.0 / spikeRateHz[c]);
        }
    }
    else if (activeChannel <= self.activeSpikes.count) {
        long channelNum = [self.activeSpikes[activeChannel] intValue];
        nextSpikeRateHz[channelNum] = rate;
        nextRateTimeS[channelNum] = changeTimeS;
        nextSpikeTimeS[channelNum] = MIN(nextSpikeTimeS[channelNum], changeTimeS + 1.0 / spikeRateHz[channelNum]);
    }
}

- (void)spikeData;
{
    if (self.activeSpikes.count == 0) {
        return;
    }
    double timeNowS = [LLSystemUtil getTimeS];
    for (long channel = 0; channel < self.activeSpikes.count; channel++) {
        long channelNum = [self.activeSpikes[channel] intValue];
        if (channelNum == VBLBit) {
            continue;
        }
        if (spikeRateHz[channelNum] <= 0) {
            if (![self checkSpikeRateChangeForChannel:channelNum] || spikeRateHz[channelNum] <= 0) {
                continue;
            }
        }
        // Check that we haven't overflowed the short int range (from a pause or delay in debugging
        float timeMS = (nextSpikeTimeS[channelNum] - timestampRefS) *
                                                                (1000.0 / [self.DIPeriodMS[channelNum] floatValue]);
        if (timeMS > SHRT_MAX || timeMS < SHRT_MIN) {                       // overflow from pause
            nextSpikeTimeS[channelNum] = timeNowS + 1.0 / spikeRateHz[channelNum];
            continue;
        }
        if (!randomSpikes) {                   // periodic spikes
            while (timeNowS >= nextSpikeTimeS[channelNum]) {
                short timestamp = (nextSpikeTimeS[channelNum] - timestampRefS) *
                                                        (1000.0 / [self.DIPeriodMS[channelNum] floatValue]);
                [self.DIData[channelNum] appendBytes:&timestamp length:sizeof(short)];
                nextSpikeTimeS[channelNum] += 1.0 / spikeRateHz[channelNum];
                [self checkSpikeRateChangeForChannel:channelNum];                   // did spike time increment changes rate?
            }
        }
        else {
            long ticksPerMS = (1.0 / [self.DIPeriodMS[channelNum] floatValue]);    // random spikes
            long inverseProb = 1000.0 * ticksPerMS / spikeRateHz[channelNum];
            for (double lastChannelTimeS = lastSpikeTimeS[channelNum]; lastChannelTimeS < timeNowS;
                                                                lastChannelTimeS += 0.001 / ticksPerMS) {
                if (nextRateTimeS[channelNum] > 0 && lastChannelTimeS > nextRateTimeS[channelNum]) {  // check for rate change
                    spikeRateHz[channelNum] = nextSpikeRateHz[channelNum];
                    nextRateTimeS[channelNum] = -1;
                    inverseProb = 1000.0 * ticksPerMS / spikeRateHz[channelNum];
                }
                if ((rand() % inverseProb) == 0) {
                    short timestamp = (lastChannelTimeS - timestampRefS) * 1000.0 * ticksPerMS;
                    [self.DIData[channelNum] appendBytes:&timestamp length:sizeof(short)];
                }
            }
            lastSpikeTimeS[channelNum] = timeNowS;                                 // update spike time
        }
    }
}

- (void)updateEyePositions:(double)timeNowS;
{
    long eyeIndex;
    BOOL fixate;
    NSPoint eyePositionDeg[kEyes];
    NSAffineTransform __autoreleasing *theDegToUnits[kEyes];
    float eyeAIPeriodMS;
    double deltaS, noChangeProb;
    
    // If we are in the middle of the saccade, do the next step of for the saccade
    if (self.saccade != nil) {
        [self.saccade nextPositions:eyePosition];
        if ([self.saccade done]) {
            self.saccade = nil;
            nextSaccadeTimeS = timeNowS + eyeIntervalS;
        }
    }

    // Otherwise, if it is time for a saccade, initialize one
    else if (timeNowS > nextSaccadeTimeS) {
        if (eyeTargetPresent) {
            fixate = YES;
            if (spontBreaksPerS > 0 && lastSpontBreakCheckTimeS > 0) {
                deltaS = timeNowS - lastSpontBreakCheckTimeS;
                noChangeProb = exp(deltaS * log(1.0 - spontBreaksPerS)); 
                fixate = (rand() % 1000 <= noChangeProb * 1000.0);
            }
            lastSpontBreakCheckTimeS = timeNowS;
        }
        else {
            fixate = NO;
        }
        eyeAIPeriodMS = [self.AIPeriodMS[0] floatValue];
        for (eyeIndex = kLeftEye; eyeIndex < kEyes; eyeIndex++) {
            [degToUnits[eyeIndex] invert];
            eyePositionDeg[eyeIndex] = [degToUnits[eyeIndex] transformPoint:eyePosition[eyeIndex]];
            [degToUnits[eyeIndex] invert];
            theDegToUnits[eyeIndex] = degToUnits[eyeIndex];
        }
        if (fixate) {
            self.saccade = [[LLSynthBinocSaccade alloc] initFrom:eyePositionDeg
                    to:NSMakePoint(self.eyeTargetDeg.x + offsetDeg.x, self.eyeTargetDeg.y + offsetDeg.y)
                    degToUnits:theDegToUnits samplePerMS:eyeAIPeriodMS];
        }
        else {
            self.saccade = [[LLSynthBinocSaccade alloc] initFrom:eyePositionDeg
                    degToUnits:theDegToUnits samplePerMS:eyeAIPeriodMS];
            lastSpontBreakCheckTimeS = 0;
        }
        [self.saccade nextPositions:eyePosition];
    } 
}

- (void)VBLData;
{
    short timestamp;
    long ticksPerS;
    double timeNow;
        
    if (VBLRateHz == 0) {
        return;
    }
    timeNow = [LLSystemUtil getTimeS];
    if (timeNow < nextVBLTimeS) {
        return;
    }
    if ((enabledDIChannels & (0x1 << VBLChannel)) == 0) {
        return;
    }
    ticksPerS = (1000.0 / [self.DIPeriodMS[VBLChannel] longValue]);
    self.DIData[VBLChannel] = [NSMutableData dataWithLength:0];
    while (timeNow >= nextVBLTimeS) {
        timestamp = (nextVBLTimeS - timestampRefS) * ticksPerS;
        [self.DIData[VBLChannel] appendBytes:&timestamp length:sizeof(short)];
        nextVBLTimeS += 1.0 / VBLRateHz;
    }
}

@end
