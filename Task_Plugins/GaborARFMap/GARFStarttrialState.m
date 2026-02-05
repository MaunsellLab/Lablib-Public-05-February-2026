//
// GARFStarttrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "GARFStarttrialState.h"
#import "GARFUtilities.h"
#import "GARF.h"
#import <Lablib/LLSystemUtil.h>

@implementation GARFStarttrialState

- (void)stateAction;
{
    long lValue;
    EyeWindowData respWindowData;
    
    trialCounter++;
    
// Prepare structures describing the response window
    
    [task.eyeCalibrator nextCalibrationPosition];
    [task.stimController setScaleOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
    [task.respWindow setAzimuthDeg:[task.stimuli taskGabor].azimuthDeg elevationDeg:[task.stimuli taskGabor].elevationDeg];
    [task.respWindow setRadiusDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kGARFRespWindowWidthDegKey] / 2.0];
    respWindowData.index = 0;
    respWindowData.windowDeg = task.respWindow.rectDeg;
    respWindowData.windowUnits = [task.eyeCalibrator unitRectFromDegRect:respWindowData.windowDeg];

    // Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataDoc putEvent:@"stopDataCollection"];
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    [task.digitalOut outputTrialStartWithData:trialCounter];
    
    [task.behaveMonitor startTrial:task.trial.targetOnTimeMS];
    task.stimuli.trialStartTimeS = [LLSystemUtil getTimeS];
    [task.dataDoc putEvent:@"responseWindow" withData:&respWindowData];
    [task.dataDoc putEvent:@"taskGabor" withData:(Ptr)[[task.stimuli taskGabor] gaborData]];
    [task.dataDoc putEvent:@"mappingGabor0" withData:(Ptr)[[task.stimuli mappingGabor0] gaborData]];
    [task.dataDoc putEvent:@"mappingGabor1" withData:(Ptr)[[task.stimuli mappingGabor1] gaborData]];
    TrialDesc trial = task.trial;
    [task.dataDoc putEvent:@"trial" withData:&trial];
    lValue = 0;
    [task.digitalOut outputEventName:@"instructTrial" withData:trial.instructTrial];
    [task.digitalOut outputEventName:@"catchTrial" withData:trial.catchTrial];
    
    NSDateComponents *components = [[NSCalendar currentCalendar] components:(NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond | NSCalendarUnitNanosecond) fromDate:[NSDate date]];
    long timeNowHHMMSS     = components.hour * 1e7 + components.minute * 1e5 + components.second * 1e3 + components.nanosecond/1000000;
    long timeMilliseconds  = components.hour * 3600000 + components.minute * 60000 + components.second * 1000 + components.nanosecond / 1000000 ;
    long first5Digits      = timeMilliseconds / 10000; // first 5 digits and last 4 digits are seperately sent as digital codes to Nev file
    long last4Digits       = timeMilliseconds % 10000;

    NSLog(@"current clock time HHMMSS.SSS: %ld (%ld ms)", timeNowHHMMSS, timeMilliseconds);
//    NSLog(@"First 5 digits of current time in ms (HHMMS....): %ld", first5Digits);
//    NSLog(@"Last 4 digits of current time in (.....S.SSS): %ld", last4Digits);
   
    [task.dataDoc putEvent:@"sampleZero" withData:&timeMilliseconds];    // for now, it is used for aligning NEV data and Lablib data
    NSArray *namesTime = [NSArray arrayWithObjects:@"sampleZero", @"sampleZero1", nil];
    float dataTime[] = {first5Digits, last4Digits};
    [task.digitalOut outputEventNames:namesTime withData:dataTime];
    
    [task.dataDoc putEvent:@"spikeZero" withData:&lValue];
    // Restart data collection immediately after declaring the zerotimes
    [task.dataController enableDevices];
    [task.dataController enableData];
}

- (NSString *)name;
{
    return @"GARFStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"GARFEndtrial"];
    }
    else if (task.behaveMonitor.state > kBehaveStateBlocked) {
        return [task.stateSystem stateNamed:@"GARFFixon"];
    }
    else {
        return nil;
    }
}

@end
