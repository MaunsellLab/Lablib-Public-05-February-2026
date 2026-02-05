//
// FTStarttrialState.m
// Fixate Task
//
// Copyright 2003-2026. All rights reserved.
//

#import "FTStarttrialState.h"
#import "FT.h"
#import "FTUtilities.h"

@implementation FTStarttrialState

- (void)stateAction {

    long longValue;
    // Prepare structures describing the fixation and response windows;
    [task.eyeCalibrator nextCalibrationPosition];
    [task.stimController setScaleOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
    
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController readDataFromDevices];
    [task.collectorTimer fire];
    longValue = 0;
    [task.dataDoc putEvent:@"trialStart" withData:&longValue];
    longValue = kAIPeriodMS;
    [task.dataDoc putEvent:@"sampleZero" withData:&longValue];
    longValue = kTimestampTickMS;
    [task.dataDoc putEvent:@"spikeZero" withData:&longValue];
    longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kFTFixateMSKey];
    [task.behaveMonitor startTrial:longValue];
    [task.dataController enableDevices];
    [task.dataController enableData];
}

- (NSString *)name {

    return @"Starttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return  [task.stateSystem stateNamed:@"Endtrial"];
    }
    else if (task.behaveMonitor.state > kBehaveStateBlocked) {
        return [task.stateSystem stateNamed:@"Fixon"];
    }
    else {
        return nil;
    }
}
@end
