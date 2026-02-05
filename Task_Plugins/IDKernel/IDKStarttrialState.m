//
// IDKStarttrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDK.h"
#import "IDKStarttrialState.h"
#import "IDKUtilities.h"
#import "IDKLocBias.h"
#import <Lablib/LLRDK.h>

@implementation IDKStarttrialState

- (void)stateAction;
{
    // Prepare structures describing the response window;
    // Stop data collection before this block of events, and force all the data to be read.
    [IDKTask.dataController disableData];
    [IDKTask.dataController disableDevices];
    [IDKTask.dataController readDataFromDevices];        // flush data buffers
    [IDKTask.collectorTimer fire];
    [IDKTask.dataController logEntry:[NSString stringWithFormat:@"IDKernel trial %ld", IDKTask.trialCounter]];

    // set eye calibration position before behaveMonitor startTrial or stimController setScaleOffsetDeg
    // also, the nextCalibrationPosition must be settled before making the movie in makeStimuli
    [IDKTask.eyeCalibrator nextCalibrationPosition];
    [IDKTask.stimController setScaleOffsetDeg:IDKTask.eyeCalibrator.calibrationOffsetPointDeg];
    
    [IDKTask.stimuli makeStimuli];
    long trialCounter = IDKTask.trialCounter = IDKTask.trialCounter + 1;
    [IDKTask.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    TrialDesc trial = IDKTask.trial;
    [IDKTask.dataDoc putEvent:@"trial" withData:&trial];
    [IDKTask.dataDoc putEvent:@"blockStatus" withData:(void *)IDKTask.pBS];
    float RFBias = [IDKTask.locBias RFBias];
    [IDKTask.dataDoc putEvent:@"RFBias" withData:&RFBias];
    [IDKTask.behaveMonitor startTrial:IDKTask.trial.preStepMS + IDKTask.trial.stepMS + IDKTask.trial.targetDelayMS];
    IDKTask.stimuli.trialStartTimeS = IDKTask.behaveMonitor.trialStartDayTimeS;
    
    // Update for dots on both sides, doing the changing side first
    for (long side = 0; side < kNumSides; side++) {
        long dotsSide = (side == 0) ? IDKTask.trial.changeSide : 1 - IDKTask.trial.changeSide;
        LLEyeWindow *theWindow = IDKTask.respWindows[dotsSide];
        [theWindow setRadiusDeg:[IDKTask.defaults floatForKey:kIDKRespWindowWidthDegKey] / 2.0];
        LLRDK *theDots = IDKTask.stimuli.dots[dotsSide];
        [theWindow setAzimuthDeg:theDots.azimuthDeg elevationDeg:theDots.elevationDeg];
        theWindow.color = (side == 0) ? [NSColor colorWithDeviceRed:0.25 green:0.85 blue:0.50 alpha:1.0] :
                                        [NSColor colorWithDeviceRed:0.95 green:0.55 blue:0.50 alpha:1.0];
        EyeWindowData respWindowData = theWindow.data;
        [IDKTask.dataDoc putEvent:@"responseWindow" withData:&respWindowData];
        
        NSString *preStr = (side == 0) ? @"change" : @"noChange";
        [IDKTask.dataDoc putEvent:[NSString stringWithFormat:@"%@Dots", preStr]
                withData:[IDKTask.stimuli.dots[dotsSide] dotsData]];
        NSData *noiseCohData = [IDKTask.stimuli noiseCohsForSide:dotsSide];
        [IDKTask.dataDoc putEvent:[NSString stringWithFormat:@"%@CohsPC", preStr]
                withData:(char *)noiseCohData.bytes lengthBytes:noiseCohData.length];
        NSData *noiseTimeData = [IDKTask.stimuli noiseTimesForSide:dotsSide];
       [IDKTask.dataDoc putEvent:[NSString stringWithFormat:@"%@TimesMS", preStr]
                withData:(char *)noiseTimeData.bytes lengthBytes:noiseTimeData.length];
    }
    long lValue = 0;
    [IDKTask.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [IDKTask.dataDoc putEvent:@"spikeZero" withData:&lValue];

    // Restart data collection immediately after declaring the zerotimes
    [IDKTask.dataController enableDevices];
    [IDKTask.dataController enableData];
    [IDKTask.digitalOut outputTrialStartWithData:trialCounter];
}

- (void)logArray:(NSData *)theData theName:(NSString *)nameStr index:(long)dataIndex;
{
    long numDone = 0;
    long numEntries = theData.length / sizeof(long);
    NSLog(@"IDKStarttrialState: Contents of %@ %ld; %ld entries", nameStr, dataIndex, numEntries);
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
    return @"IDKStarttrial";
}

- (LLState *)nextState;
{
    if (IDKTask.mode == kTaskIdle || IDKTask.behaveMonitor.state == kBehaveStateDone) {
        return  [IDKTask.stateSystem stateNamed:@"IDKEndtrial"];
    }
    else if (IDKTask.behaveMonitor.state > kBehaveStateBlocked) {
        return [IDKTask.stateSystem stateNamed:@"IDKFixon"];
    }
    else {
        return nil;
    }
}

@end
