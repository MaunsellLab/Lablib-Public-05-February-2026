//
// IDRStarttrialState.m
//
// Copyright 2025-2026 All rights reserved.
//

#import "IDR.h"
#import "IDRStarttrialState.h"
#import "IDRUtilities.h"
#import "IDRLocBias.h"
#import <Lablib/LLRDK.h>

@implementation IDRStarttrialState

- (void)stateAction;
{
    // Prepare structures describing the response window;
    // Stop data collection before this block of events, and force all the data to be read.
    [IDRTask.dataController disableData];
    [IDRTask.dataController disableDevices];
    [IDRTask.dataController readDataFromDevices];        // flush data buffers
    [IDRTask.collectorTimer fire];
    [IDRTask.dataController logEntry:[NSString stringWithFormat:@"IDReadout trial %ld", IDRTask.trialCounter]];

    // set eye calibration position before behaveMonitor startTrial or stimController setScaleOffsetDeg
    // also, the nextCalibrationPosition must be settled before making the movie in makeStimuli
    [IDRTask.eyeCalibrator nextCalibrationPosition];
    [IDRTask.stimController setScaleOffsetDeg:IDRTask.eyeCalibrator.calibrationOffsetPointDeg];
    
    [IDRTask.stimuli makeStimuli];
    long trialCounter = IDRTask.trialCounter = IDRTask.trialCounter + 1;
    [IDRTask.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    TrialDesc trial = IDRTask.trial;
    [IDRTask.dataDoc putEvent:@"trial" withData:&trial];
    [IDRTask.dataDoc putEvent:@"blockStatus" withData:(void *)IDRTask.pBS];
    float RFBias = [IDRTask.locBias RFBias];
    [IDRTask.dataDoc putEvent:@"RFBias" withData:&RFBias];
    [IDRTask.behaveMonitor startTrial:IDRTask.trial.preStepMS + IDRTask.trial.stepMS + IDRTask.trial.targetDelayMS];
    IDRTask.stimuli.trialStartTimeS = IDRTask.behaveMonitor.trialStartDayTimeS;
    
    // Update for dots on both sides, doing the changing side first
    for (long side = 0; side < kNumSides; side++) {
        long dotsSide = (side == 0) ? IDRTask.trial.changeSide : 1 - IDRTask.trial.changeSide;
        LLEyeWindow *theWindow = IDRTask.respWindows[dotsSide];
        [theWindow setRadiusDeg:[IDRTask.defaults floatForKey:kIDRRespWindowWidthDegKey] / 2.0];
        LLRDK *theDots = IDRTask.stimuli.dots[dotsSide];
        [theWindow setAzimuthDeg:theDots.azimuthDeg elevationDeg:theDots.elevationDeg];
        theWindow.color = (side == 0) ? [NSColor colorWithDeviceRed:0.25 green:0.85 blue:0.50 alpha:1.0] :
                                        [NSColor colorWithDeviceRed:0.95 green:0.55 blue:0.50 alpha:1.0];
        EyeWindowData respWindowData = theWindow.data;
        [IDRTask.dataDoc putEvent:@"responseWindow" withData:&respWindowData];
        NSString *preStr = (side == 0) ? @"change" : @"noChange";
        [IDRTask.dataDoc putEvent:[NSString stringWithFormat:@"%@Dots", preStr]
                withData:[IDRTask.stimuli.dots[dotsSide] dotsData]];
        NSData *noiseCohData = [IDRTask.stimuli noisePrefCohsForSide:dotsSide];
        [IDRTask.dataDoc putEvent:[NSString stringWithFormat:@"%@PrefCohsPC", preStr]
                withData:(char *)noiseCohData.bytes lengthBytes:noiseCohData.length];
        noiseCohData = [IDRTask.stimuli noiseProbeCohsForSide:dotsSide];
        [IDRTask.dataDoc putEvent:[NSString stringWithFormat:@"%@ProbeCohsPC", preStr]
                withData:(char *)noiseCohData.bytes lengthBytes:noiseCohData.length];
        NSData *noiseTimeData = [IDRTask.stimuli noiseTimesForSide:dotsSide];
        [IDRTask.dataDoc putEvent:[NSString stringWithFormat:@"%@TimesMS", preStr]
                withData:(char *)noiseTimeData.bytes lengthBytes:noiseTimeData.length];
    }
    long lValue = 0;
    [IDRTask.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [IDRTask.dataDoc putEvent:@"spikeZero" withData:&lValue];

    // Restart data collection immediately after declaring the zerotimes
    [IDRTask.dataController enableDevices];
    [IDRTask.dataController enableData];
    [IDRTask.digitalOut outputTrialStartWithData:trialCounter];
}

- (void)logArray:(NSData *)theData theName:(NSString *)nameStr index:(long)dataIndex;
{
    long numDone = 0;
    long numEntries = theData.length / sizeof(long);
    NSLog(@"IDRStarttrialState: Contents of %@ %ld; %ld entries", nameStr, dataIndex, numEntries);
    long *ptr = (long *)theData.bytes;
    long outLimit = 0;
    while (numDone < numEntries) {
        NSString *str = @"   ";
        outLimit = MIN(outLimit + 10, numEntries);
        while (numDone < outLimit) {
            str = [str stringByAppendingFormat:@" %8ld", *ptr++];
            numDone++;
        }
        [str stringByAppendingString:@" \n"];
        NSLog(@"%@", str);
    }
}

- (NSString *)name;
{
    return @"IDRStarttrial";
}

- (LLState *)nextState;
{
    if (IDRTask.mode == kTaskIdle || IDRTask.behaveMonitor.state == kBehaveStateDone) {
        return  [IDRTask.stateSystem stateNamed:@"IDREndtrial"];
    }
    else if (IDRTask.behaveMonitor.state > kBehaveStateBlocked) {
        return [IDRTask.stateSystem stateNamed:@"IDRFixon"];
    }
    else {
        return nil;
    }
}

@end
