//
// MSStarttrialState.m
//
// Copyright 2006-2024. All rights reserved.
//

#import "MSStarttrialState.h"
#import "MSUtilities.h"

@implementation MSStarttrialState

- (void)stateAction;
{
    long lValue;
    EyeWindowData fixWindowData, respWindowData;
    eotCode = keyCode = -1;
    msTask.trialCounter++;
    
    // Prepare structures describing the fixation and response windows
    fixWindowData.index = msTask.eyeCalibrator.nextCalibrationPosition;
    [msTask.synthDataDevice setOffsetDeg:msTask.eyeCalibrator.calibrationOffsetPointDeg];            // keep synth data on offset fixation

    [msTask.respWindow setAzimuthDeg:msTask.pT->azimuthDeg elevationDeg:msTask.pT->elevationDeg];
    [msTask.respWindow setRadiusDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kMSRespWindowWidthDegKey] / 2.0];
    msTask.respWindow.index = msTask.pT->positionIndex;
    respWindowData.windowDeg = msTask.respWindow.rectDeg;
    respWindowData.windowUnits = [msTask.eyeCalibrator unitRectFromDegRect:msTask.respWindow.rectDeg];

    // Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [msTask.dataDoc putEvent:@"stopDataCollection"];
    [msTask.dataController disableData];
    [msTask.dataController disableDevices];
    [msTask.dataController readDataFromDevices];        // flush data buffers
    [msTask.collectorTimer fire];
    long numTrials = msTask.trialCounter;
    [msTask.dataDoc putEvent:@"trialStart" withData:&numTrials];
    [msTask.digitalOut outputTrialStartWithData:numTrials];
    [msTask.behaveMonitor startTrial:msTask.pT->fixateMS + msTask.pT->goalDurMS + msTask.pT->delayMS];

    [msTask.dataDoc putEvent:@"trial" withData:msTask.pT];
    lValue = 0;
    NSDateComponents *components = [[NSCalendar currentCalendar] components:(NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond | NSCalendarUnitNanosecond) fromDate:[NSDate date]];
//    long timeNowHHMMSS     = components.hour * 1e7 + components.minute * 1e5 + components.second * 1e3 + components.nanosecond/1000000;
    long timeMilliseconds  = components.hour * 3600000 + components.minute * 60000 + components.second * 1000 + components.nanosecond / 1000000 ;
    long first5Digits      = timeMilliseconds / 10000; // first 5 digits and last 4 digits are seperately sent as digital codes to Nev file
    long last4Digits       = timeMilliseconds % 10000;

    [msTask.dataDoc putEvent:@"sampleZero" withData:&timeMilliseconds];    // for now, it is used for aligning NEV data and Lablib data
    NSArray *namesTime = [NSArray arrayWithObjects:@"sampleZero", @"sampleZero1", nil];
    float dataTime[] = {first5Digits, last4Digits};
    [msTask.digitalOut outputEventNames:namesTime withData:dataTime];
    
    [msTask.dataDoc putEvent:@"spikeZero" withData:&lValue];
    
    // Restart data collection immediately after declaring the zerotimes
    [msTask.dataController enableDevices];
    [msTask.dataController enableData];
    [msTask.dataDoc putEvent:@"eyeLeftCalibration" withData:[msTask.eyeCalibrator calibrationDataForEye:kLeftEye]];
    [msTask.dataDoc putEvent:@"eyeRightCalibration" withData:[msTask.eyeCalibrator calibrationDataForEye:kRightEye]];
    [msTask.dataDoc putEvent:@"eyeWindow" withData:&fixWindowData];
    [msTask.dataDoc putEvent:@"responseWindow" withData:&respWindowData];
}

- (NSString *)name {

    return @"MSStarttrial";
}

- (LLState *)nextState {

    if (msTask.mode == kTaskIdle || msTask.behaveMonitor.state == kBehaveStateDone) {
        return  [msTask.stateSystem stateNamed:@"MSEndtrial"];
    }
    else if (msTask.behaveMonitor.state > kBehaveStateBlocked) {
        return [msTask.stateSystem stateNamed:@"MSFixon"];
    }
    else {
        return nil;
    }

}

@end
