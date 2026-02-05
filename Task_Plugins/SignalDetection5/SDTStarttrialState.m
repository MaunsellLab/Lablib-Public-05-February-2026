//
// SDTStarttrialState.m
// Signal Detection 5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDTStarttrialState.h"
#import "SDTUtilities.h"

@implementation SDTStarttrialState

- (void)stateAction;
{
    eotCode = keyCode = -1;
    trialCounter++;
    
    if (task.stimuli.targetSpot.enabled) {
        NSLog(@"Error: Target Spot is enabled at trial start");
    }

    // Prepare structures describing the fixation and response windows;
    [task.eyeCalibrator nextCalibrationPosition];
    [task.stimController setScaleOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
    [task.synthDataDevice setOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
    [fixWindow setRadiusDeg:[task.defaults floatForKey:kSDTFixWindowWidthDegKey] / 2.0];
//    [task.stimuli.targetSpot bindValuesToKeysWithPrefix:@"SDTTarg"];
//    [task.stimuli.nonTargetSpot bindValuesToKeysWithPrefix:@"SDTNonTarg"];

    if ([task.defaults boolForKey:kSDTRandomTargetSpotsKey]) {
        if (rand() % 2) {
            float oldAziDeg = task.stimuli.targetSpot.azimuthDeg;
            float oldEleDeg = task.stimuli.targetSpot.elevationDeg;
            LLFixTarget *targetSpot = task.stimuli.targetSpot;
            LLFixTarget *nonTargetSpot = task.stimuli.nonTargetSpot;
            [targetSpot directSetAzimuthDeg:nonTargetSpot.azimuthDeg elevationDeg:nonTargetSpot.elevationDeg];
            [nonTargetSpot directSetAzimuthDeg:oldAziDeg elevationDeg:oldEleDeg];
        }
    }
    LLFixTarget *cueSpot = [task.stimuli cueSpot];
    Location respLoc = (trial.validTrial) ? trial.attendLoc : !trial.attendLoc;
    LLGabor *theGabor = [task.stimuli gaborAtLocation:respLoc];

//    [cueSpot setAzimuthDeg:theGabor.azimuthDeg elevationDeg:theGabor.elevationDeg];
    [cueSpot directSetAzimuthDeg:theGabor.azimuthDeg elevationDeg:theGabor.elevationDeg];

    NSColor *correctColor = [NSColor colorWithDeviceRed:0.00 green:0.75 blue:0.00 alpha:1.0];
    NSColor *wrongColor = [NSColor colorWithDeviceRed:0.95 green:0.55 blue:0.50 alpha:1.0];
    if (!trial.nonTargetTrial) {
        targetWindow.color = correctColor;
        nonTargetWindow.color = wrongColor;
        cueSpot.foreColor = task.stimuli.targetSpot.foreColor;
        cueSpot.foreColor = [cueSpot.foreColor colorWithAlphaComponent:[task.defaults floatForKey:kSDTTargetCueAlphaKey]];
        if (!trial.validTrial & ![task.defaults boolForKey:kSDTCueSpotInvalidKey]) {
            cueSpot.foreColor = [cueSpot.foreColor colorWithAlphaComponent: 0.00];
        }
    }
    else {
        targetWindow.color = wrongColor;
        nonTargetWindow.color = correctColor;
        cueSpot.foreColor = task.stimuli.nonTargetSpot.foreColor;
        cueSpot.foreColor = [cueSpot.foreColor colorWithAlphaComponent:[task.defaults floatForKey:kSDTNonTargetCueAlphaKey]];
        if (!trial.validTrial & ![task.defaults boolForKey:kSDTCueSpotInvalidKey]) {
            cueSpot.foreColor = [cueSpot.foreColor colorWithAlphaComponent: 0.00];
        }
    }
    [targetWindow setAzimuthDeg:task.stimuli.targetSpot.azimuthDeg
                                                elevationDeg:task.stimuli.targetSpot.elevationDeg];
    [targetWindow setRadiusDeg:[task.defaults floatForKey:kSDTRespWindowWidthDegKey] / 2.0];
    [nonTargetWindow setAzimuthDeg:task.stimuli.nonTargetSpot.azimuthDeg
                                                elevationDeg:task.stimuli.nonTargetSpot.elevationDeg];
    [nonTargetWindow setRadiusDeg:[task.defaults floatForKey:kSDTRespWindowWidthDegKey] / 2.0];

    
    long lValue = 0;
    // Stop data collection before this block of events, and force all the data to be readcollectorTimer
    // Restart data collection immediately after declaring the zerotimes
    [task.dataDoc putEvent:@"stopDataCollection"];
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    [task.digitalOut outputTrialStartWithData:trialCounter];
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)&IDBlockStatus];

    [task.dataDoc putEvent:@"trial" withData:&trial];
    
    NSDateComponents *components = [[NSCalendar currentCalendar] components:(NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond | NSCalendarUnitNanosecond) fromDate:[NSDate date]];
    long timeNowHHMMSS     = components.hour * 1e7 + components.minute * 1e5 + components.second * 1e3 + components.nanosecond/1000000;
    long timeMilliseconds  = components.hour * 3600000 + components.minute * 60000 + components.second * 1000 + components.nanosecond / 1000000 ;
    long first5Digits      = timeMilliseconds / 10000; // first 5 digits and last 4 digits are seperately sent as digital codes to Nev file
    long last4Digits       = timeMilliseconds % 10000;

    NSLog(@"current clock time HHMMSS.SSS: %ld (%ld ms)", timeNowHHMMSS, timeMilliseconds);
    NSLog(@"First 5 digits of current time in ms (HHMMS....): %ld", first5Digits);
    NSLog(@"Last 4 digits of current time in (.....S.SSS): %ld", last4Digits);
   
    [task.dataDoc putEvent:@"sampleZero" withData:&timeMilliseconds];    // for now, it is used for aligning NEV data and Lablib data
    NSArray *namesTime = [NSArray arrayWithObjects:@"sampleZero", @"sampleZero1", nil];
    float dataTime[] = {first5Digits, last4Digits};
    [task.digitalOut outputEventNames:namesTime withData:dataTime];
    
    [task.dataDoc putEvent:@"spikeZero" withData:&lValue];
    [task.digitalOut outputEventName:@"superBlock" withData: IDBlockStatus.superBlock];
    
    // Restart data collection immediately after declaring the zerotimes
    [task.dataController enableDevices];
    [task.dataController enableData];

    // FIXME: Need to set the correct time for the behaveMonitor here.
    [task.behaveMonitor startTrial:1000];
    [task.dataDoc putEvent:@"eyeLeftCalibration" withData:[task.eyeCalibrator calibrationDataForEye:kLeftEye]];
    [task.dataDoc putEvent:@"eyeRightCalibration" withData:[task.eyeCalibrator calibrationDataForEye:kRightEye]];
    EyeWindowData windowData = fixWindow.data;
    [task.dataDoc putEvent:@"eyeWindow" withData:&windowData];
    windowData = targetWindow.data;
    [task.dataDoc putEvent:@"targetWindow" withData:&windowData];
    windowData = nonTargetWindow.data;
    [task.dataDoc putEvent:@"nonTargetWindow" withData:&windowData];
    NSArray *names = [NSArray arrayWithObjects:@"instructTrial", @"decoyTrial", @"validTrial", @"nonTargetTrial", 
                      @"stimTrial", @"laserPowerMW", @"attendLoc", nil];
    float data[] = {trial.instructTrial, trial.decoyTrial, trial.validTrial, trial.nonTargetTrial, trial.stimTrial,
                    trial.laserPowerMW, trial.attendLoc};
    [task.digitalOut outputEventNames:names withData:data];
}

- (NSString *)name;
{
    return @"SDTStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"SDTEndtrial"];
    }
    if (task.behaveMonitor.state > kBehaveStateBlocked) {
        return [task.stateSystem stateNamed:@"SDTFixon"];
    }
    else {
        return nil;
    }
}

@end
