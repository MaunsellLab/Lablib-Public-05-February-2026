//
// LLDigitalOut.m
// Lablib
//
// Copyright 2007-2026. All rights reserved.
//
// We output 16-bit words as pairs: a code word followed by a data word. Code words have the most significant bit
// set to 1, data words have that bit set to 0. The remaining 15 bits are used for encoding data.  We always
// interpret these data values as uint15
//
// Each digital code is based on two letters. We send the ascii value of each letter using 7 bits each.
//

#import <Lablib/LLDigitalOut.h>
#import <Lablib/LLSystemUtil.h>

#define kDoDigitalOutputKey     @"LLDoDigitalOutput"

@implementation LLDigitalOut

NSLock *lock;

- (long)dataForTaskName:(NSString *)theTask;
{
    static BOOL warned = NO;
    
    NSNumber *data = [self.taskDict valueForKey:theTask];
    if (data == nil) {
        if (!warned) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDigitalOut dataForTaskName" informativeText:
                                    [NSString stringWithFormat:@"No code known for %@", theTask]];
            warned = YES;
        }
        return 0;
    }
    return [data longValue];
}

- (BOOL)getOutputPair:(OutputPair *)pPair name:(NSString *)eventName data:(float)data;
{
    NSString *eventCode;
    NSNumber *eventMult;
    static BOOL warned = NO;

    if (self.digitalOutDevice == nil || ![[NSUserDefaults standardUserDefaults] boolForKey:kDoDigitalOutputKey]) {
        return NO;
    }
    if ((eventCode = [self.codeDict objectForKey:eventName]) == nil) {
        if (!warned) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
             [NSString stringWithFormat:@" -outputEventName: Can't find event named \"%@\" (future errors will not be processed).", eventName]];
            warned = YES;
        }
        return NO;
    }
    if ((eventMult = [self.multDict objectForKey:eventName]) == nil) {
        if (!warned) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
             [NSString stringWithFormat:@" -outputEventName: Can't find event named \"%@\" (future errors will not be processed).", eventName]];
            warned = YES;
        }
        return NO;
    }
    pPair->code = ([eventCode characterAtIndex:0] << 8) | ([eventCode characterAtIndex:1] & 0x00ff) | 0x8000;
    data /= [eventMult floatValue];
    // We are going to pack a 16 bit signed short into a 15 bit signed short
    if (data < SHRT_MIN / 2 || data > floor(SHRT_MAX / 2)) {
        NSLog(@"LLDigitalOut: Data for event %@ is out of range (%.0f): sending 0x0000", eventName, data);
        pPair->data = 0x0000;
    }
    else {
        pPair->data = ((short)data) & 0x7fff;    // strip to 15 bits two's complement (half the 16 bit range)
    }
    return YES;
}

- (instancetype)initWithName:(NSString *)name prefix:(NSString *)prefix
                                controller:(LLDataDeviceController *)theController device:(LLDataDevice *)theDevice;
{
    if ((self = [super init])) {
        if (name == nil || prefix == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDigitalOut" informativeText:
                    @"Cannot initialize with null name or prefix"];
            return nil;
        }
        if (theController == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDigitalOut" informativeText:
                    @"Cannot initialize with null controller"];
            return nil;
        }
        if (theDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDigitalOut" informativeText:
                    @"Cannot initialize with null device"];
            return nil;
        }
        _taskName = name;
        _taskPrefix = prefix;
        _dataController = theController;
        _digitalOutDevice = theDevice;
        lock = [[NSLock alloc] init];
        _codeDict = @{
            @"attendLoc" :          @"AL",
            @"azimuth" :            @"AZ",
            @"break" :              @"BR",
            @"contrast" :           @"CO",
            @"contrast0" :          @"C0",
            @"contrast1" :          @"C1",
            @"catchTrial" :         @"CT",
            @"decoyTrial" :         @"DT",
            @"delayMS" :            @"DL",
            @"direction" :          @"DI",
            @"direction0" :         @"D0",
            @"direction1" :         @"D1",
            @"eccentricity" :       @"EC",
            @"elevation" :          @"EL",
            @"fixate" :             @"FI",
            @"fixOn" :              @"FO",
            @"fixOff" :             @"FF",
            @"goalDurMS" :          @"GD",
            @"idle" :               @"ID",
            @"instructTrial" :      @"IT",
            @"laserPowerMW" :       @"LP",
            @"location" :           @"LO",
            @"mapping0" :           @"M0",
            @"mapping1" :           @"M1",
            @"nonTargetTrial" :     @"NT",
            @"optoDelay" :          @"OD",
            @"opto1DurMS" :         @"1R",
            @"opto1DelayMS" :       @"1D",
            @"opto1PowerMW" :       @"1P",
            @"orientation" :        @"OR",
            @"polarAngle" :         @"PA",
            @"postSaccade" :        @"PE",
            @"powerBaseMW" :        @"P0",
            @"powerStimMW" :        @"P1",
            @"powerStimUW" :        @"P2",
            @"powerDurMS" :         @"PD",
            @"pulseTrainOn" :       @"PO",
            @"preStimDurMS" :       @"PS",
            @"quenchDelayMS" :      @"QW",
            @"quenchPowerMW" :      @"QP",
            @"quenchDurMS" :        @"QD",
            @"radius" :             @"RA",
            @"rampDone" :           @"RD",
            @"rampDurMS" :          @"RP",
            @"reset" :              @"RS",
            @"reward" :             @"RE",
            @"rfStimOff" :          @"RF",
            @"rfStimOn" :           @"RN",
            @"saccade" :            @"SA",
            @"sampleZero" :         @"SZ",
            @"sampleZero1" :        @"Z1",
            @"settingsCode" :       @"SC",
            @"spatialFreq" :        @"SF",
            @"spatialFreq0" :       @"S0",
            @"spatialFreq1" :       @"S1",
            @"speed" :              @"SP",
            @"sigma" :              @"SI",
            @"stimTrial" :          @"SM",
            @"stimType" :           @"ST",
            @"stimIndex" :          @"SX",
            @"stimulusOff" :        @"OF",
            @"stimulusOn" :         @"ON",
            @"superBlock" :         @"SB",
            @"targetOn" :           @"TO",
            @"taskCode" :           @"GR",
            @"taskGabor" :          @"TG",
            @"temporalFreq" :       @"TF",
            @"temporalFreq0" :      @"T0",
            @"temporalFreq1" :      @"T1",
            @"toneOn" :             @"AT",
            @"toneIntensity" :      @"AI",
            @"toneDuration" :       @"AD",
            @"trialCertify" :       @"TC",
            @"trialEnd" :           @"TE",
            @"trialStart" :         @"TS",
            @"type0" :              @"X0",
            @"type1" :              @"X1",
            @"validTrial" :         @"VT",
            @"visualBasePC" :       @"VB",
            @"visualDurMS" :        @"VD",
            @"visualRampDurMS" :    @"VR",
            @"visualStimPC" :       @"VP",
            @"visualStimValue" :    @"VV",
        };

        _multDict = @{
            @"attendLoc" :          @1.0,
            @"azimuth" :            @0.1,
            @"break" :              @1.0,
            @"contrast" :           @0.01,
            @"contrast0" :          @0.01,
            @"contrast1" :          @0.01,
            @"catchTrial" :         @1.0,
            @"decoyTrial" :         @1.0,
            @"delayMS" :            @1.0,
            @"direction" :          @0.1,
            @"direction0" :         @0.1,
            @"direction1" :         @0.1,
            @"eccentricity" :       @0.1,
            @"elevation" :          @0.1,
            @"fixate" :             @1.0,
            @"fixOn" :              @1.0,
            @"fixOff" :             @1.0,
            @"idle" :               @1.0,
            @"goalDurMS" :          @1.0,
            @"instructTrial" :      @1.0,
            @"laserPowerMW" :       @1.0,
            @"location" :           @1.0,
            @"mapping0" :           @1.0,
            @"mapping1" :           @1.0,
            @"nonTargetTrial" :     @1.0,
            @"optoDelay" :          @1.0,
            @"opto1DelayMS" :       @1.0,
            @"opto1DurMS" :         @1.0,
            @"opto1PowerMW" :       @1.0,
            @"orientation" :        @0.1,
            @"polarAngle" :         @0.1,
            @"postSaccade" :        @1.0,
            @"powerBaseMW" :        @0.1,
            @"powerStimMW" :        @0.1,
            @"powerStimUW" :        @1.0,
            @"powerDurMS" :         @1.0,
            @"pulseTrainOn" :       @1.0,
            @"preStimDurMS" :       @1.0,
            @"quenchDelayMS" :      @1.0,
            @"quenchPowerMW" :      @0.1,
            @"quenchDurMS" :        @1.0,
            @"radius" :             @0.1,
            @"rampDone" :           @1.0,
            @"reward" :             @1.0,
            @"reset" :              @1.0,
            @"rfStimOff" :          @1.0,
            @"rfStimOn" :           @1.0,
            @"rampDurMS" :          @1.0,
            @"saccade" :            @1.0,
            @"sampleZero" :         @1.0,
            @"sampleZero1" :        @1.0,
            @"settingsCode" :       @1.0,
            @"spatialFreq" :        @0.01,
            @"spatialFreq0" :       @0.01,
            @"spatialFreq1" :       @0.01,
            @"speed" :              @0.1,
            @"sigma" :              @0.1,
            @"stimTrial" :          @0.1,
            @"stimType" :           @1.0,
            @"stimIndex" :          @1.0,
            @"stimulusOff" :        @1.0,
            @"stimulusOn" :         @1.0,
            @"superBlock" :         @1.0,
            @"targetOn" :           @1.0,
            @"taskCode" :           @1.0,
            @"taskGabor" :          @1.0,
            @"temporalFreq" :       @0.01,
            @"temporalFreq0" :      @0.01,
            @"temporalFreq1" :      @0.01,
            @"toneOn" :             @1.0,
            @"toneIntensity" :      @1.0,
            @"toneDuration" :       @1.0,
            @"trialCertify" :       @1.0,
            @"trialEnd" :           @1.0,
            @"trialStart" :         @1.0,
            @"type0" :              @1.0,
            @"type1" :              @1.0,
            @"validTrial" :         @1.0,
            @"visualBasePC" :       @1.0,
            @"visualDurMS" :        @1.0,
            @"visualRampDurMS" :    @1.0,
            @"visualStimPC" :       @1.0,
            @"visualStimValue" :    @0.01,
        };

        _taskDict = @{
            @"OptiPulse2" :         @1,
            @"PlaidRFMap" :         @2,
            @"GaborRFMap" :         @3,
            @"OptiPulse" :          @4,
            @"OKernel" :            @5,
            @"IncDec" :             @6,
            @"StimQuench" :         @7,
            @"MTCAN" :              @8,
            @"Transect" :           @9,
            @"Pavlop" :             @10,
            @"MTNAN" :              @11,
            @"OKPower" :            @12,
            @"IDPsych" :            @13,
            @"VFMap" :              @14,
            @"MTNC" :               @15,
            @"IDPhys" :             @16,
            @"TwoOpto" :            @17,
            @"MTND" :               @18,
            @"OptoMap" :            @19,
            @"SignalDetection5" :   @20,
            @"IDPhys2" :            @21,
            @"DotsRFMap" :          @22,
            @"IDPhys3" :            @23,
            @"MTSigma" :            @24,
            @"Staircase" :          @25,
            @"Blink" :              @26,
            @"GaborARFMap" :        @27,
            @"MemorySaccade" :      @28,
            @"AttendTuning" :       @29,
            @"IDKernel" :           @30,
            @"OptoTrain" :          @31,
            @"IDReadout" :          @32,
        };

        // check that we recognize the task name
        if (_taskDict[_taskName] == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDigitalOut" informativeText:
                [NSString stringWithFormat:
                @"Unrecognized task name %@. This task must be added to the list of known tasks.", _taskName]];
        }
        
        // check that all values (in codeDict) are unique
        NSCountedSet *codeValues = [[NSCountedSet alloc] initWithArray:_codeDict.allValues];
        for (NSNumber *code in codeValues) {
            if ([codeValues countForObject:code] > 1) {
                [LLSystemUtil runAlertPanelWithMessageText:@"LLDigitalOut" informativeText:
                 [NSString stringWithFormat:@"The code dictionary has more than one name associated with %@", code]];
            }
        }

        // check that the same keys exist in codeKeys and multKeys
        NSCountedSet *codeKeys = [[NSCountedSet alloc] initWithArray:_codeDict.allKeys];
        NSCountedSet *multKeys = [[NSCountedSet alloc] initWithArray:_multDict.allKeys];
        [codeKeys minusSet:multKeys];
        if ([codeKeys count] > 0) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDigitalOut" informativeText:
                [NSString stringWithFormat:@"The code and mult dictionaries don't have identical keys"]];
        }
   }
    return self;
}

- (BOOL)outputEventName:(NSString *)eventName withData:(float)data;
{
    BOOL result;
    
    [lock lock];
    if ((result = [self getOutputPair:&pairBuffer[0] name:eventName data:data])) {
        [self.dataController digitalOutputPairs:pairBuffer count:1];
    }
    [lock unlock];
    return result;
}

- (BOOL)outputEventNames:(NSArray *)eventNames withData:(float *)data;
{
    long pairsSent = 0;
    [lock lock];
    do {
        unsigned short bufferPairs = MIN(eventNames.count - pairsSent, kMaxPairBuffer);
        for (long index = 0; index < bufferPairs; index++) {
            if (![self getOutputPair:&pairBuffer[index] name:eventNames[index] data:data[index]]) {
                [lock unlock];
                return NO;
            }
        }
        [self.dataController digitalOutputPairs:pairBuffer count:bufferPairs];
        pairsSent += bufferPairs;
    } while (pairsSent < eventNames.count);
    [lock unlock];
    return YES;
}

// outputTrialStart outputs a "trialStart" code, followed by codes for the task and settings
- (BOOL)outputTrialStartWithData:(float)startData;
{
    NSArray *names = [NSArray arrayWithObjects:@"trialStart", @"taskCode", @"settingsCode", nil];
    NSString *settingsCodeKey = [NSString stringWithFormat:@"%@SettingsCode", self.taskPrefix];
    float codes[3] = {startData, [self dataForTaskName:self.taskName],
                                    [[NSUserDefaults standardUserDefaults] integerForKey:settingsCodeKey]};
    return [self outputEventNames:names withData:codes];
}

@end
