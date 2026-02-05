//
// ASTStarttrialState.m
// AttendTuning
//
// Copyright 2006-2026. All rights reserved.
//

#import "ASTStarttrialState.h"
#import "ASTUtilities.h"

@implementation ASTStarttrialState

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
    [fixWindow setRadiusDeg:[task.defaults floatForKey:ASTFixWindowWidthDegKey] / 2.0];

    if ([task.defaults boolForKey:ASTRandomTargetSpotsKey]) {
        if (rand() % 2) {
            float oldAziDeg = task.stimuli.targetSpot.azimuthDeg;
            float oldEleDeg = task.stimuli.targetSpot.elevationDeg;
            LLFixTarget *targetSpot = task.stimuli.targetSpot;
            LLFixTarget *nonTargetSpot = task.stimuli.nonTargetSpot;
            [targetSpot directSetAzimuthDeg:nonTargetSpot.azimuthDeg elevationDeg:nonTargetSpot.elevationDeg];
            [nonTargetSpot directSetAzimuthDeg:oldAziDeg elevationDeg:oldEleDeg];
        }
    }
    
    // Position the Gabors
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    float azimuthDeg = [defaults floatForKey:kASTAzimuthDegKey];
    float elevationDeg =  [defaults floatForKey:kASTElevationDegKey];
    [task.stimuli.gabors[0] directSetAzimuthDeg:azimuthDeg elevationDeg:elevationDeg];
    float eccDeg = [defaults floatForKey:kASTEccentricityDegKey];
    float polarDeg = [defaults floatForKey:kASTPolarAngleDegKey] + trial.separationDeg *
                                                ((trial.rotationType == kCW) ? 1 : -1);
    float polarRad = polarDeg * kRadiansPerDeg;
    [task.stimuli.gabors[1] directSetAzimuthDeg:cos(polarRad) * eccDeg elevationDeg:sin(polarRad) * eccDeg];

    NSLog(@"rotType %ld, polarDeg %.0f, sepDeg %.0f", trial.rotationType, polarDeg, trial.separationDeg);

    // Position the cue spot over the correct Gabor
    LLFixTarget *cueSpot = [task.stimuli cueSpot];
    Location respLoc = (trial.validTrial) ? trial.attendLoc : !trial.attendLoc;
    LLGabor *theGabor = [task.stimuli gaborAtLocation:respLoc];
    [cueSpot directSetAzimuthDeg:theGabor.azimuthDeg elevationDeg:theGabor.elevationDeg];

    NSColor *correctColor = [NSColor colorWithDeviceRed:0.00 green:0.75 blue:0.00 alpha:1.0];
    NSColor *wrongColor = [NSColor colorWithDeviceRed:0.95 green:0.55 blue:0.50 alpha:1.0];
    if (!trial.nonTargetTrial) {
        targetWindow.color = correctColor;
        nonTargetWindow.color = wrongColor;
        cueSpot.foreColor = task.stimuli.targetSpot.foreColor;
        cueSpot.foreColor = [cueSpot.foreColor colorWithAlphaComponent:[task.defaults floatForKey:kASTTargetCueAlphaKey]];
        if (!trial.validTrial & ![task.defaults boolForKey:ASTCueSpotInvalidKey]) {
            cueSpot.foreColor = [cueSpot.foreColor colorWithAlphaComponent: 0.00];
        }
    }
    else {
        targetWindow.color = wrongColor;
        nonTargetWindow.color = correctColor;
        cueSpot.foreColor = task.stimuli.nonTargetSpot.foreColor;
        cueSpot.foreColor = [cueSpot.foreColor colorWithAlphaComponent:[task.defaults floatForKey:kASTNonTargetCueAlphaKey]];
        if (!trial.validTrial & ![task.defaults boolForKey:ASTCueSpotInvalidKey]) {
            cueSpot.foreColor = [cueSpot.foreColor colorWithAlphaComponent: 0.00];
        }
    }
    [targetWindow setAzimuthDeg:task.stimuli.targetSpot.azimuthDeg
                                                elevationDeg:task.stimuli.targetSpot.elevationDeg];
    [targetWindow setRadiusDeg:[task.defaults floatForKey:ASTRespWindowWidthDegKey] / 2.0];
    [nonTargetWindow setAzimuthDeg:task.stimuli.nonTargetSpot.azimuthDeg
                                                elevationDeg:task.stimuli.nonTargetSpot.elevationDeg];
    [nonTargetWindow setRadiusDeg:[task.defaults floatForKey:ASTRespWindowWidthDegKey] / 2.0];

    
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
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)task.pBS];

    [task.dataDoc putEvent:@"trial" withData:&trial];
    
    NSDateComponents *components = [[NSCalendar currentCalendar]
            components:(NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond | NSCalendarUnitNanosecond)
            fromDate:[NSDate date]];
    long timeMilliseconds  = components.hour * 3600000 + components.minute * 60000 + components.second * 1000 + components.nanosecond / 1000000 ;
    long first5Digits      = timeMilliseconds / 10000; // first 5 digits and last 4 digits are seperately sent as digital codes to Nev file
    long last4Digits       = timeMilliseconds % 10000;

    [task.dataDoc putEvent:@"sampleZero" withData:&timeMilliseconds];    // for now, it is used for aligning NEV data and Lablib data
    NSArray *namesTime = [NSArray arrayWithObjects:@"sampleZero", @"sampleZero1", nil];
    float dataTime[] = {first5Digits, last4Digits};
    [task.digitalOut outputEventNames:namesTime withData:dataTime];
    
    [task.dataDoc putEvent:@"spikeZero" withData:&lValue];
    // FIXME: Do we need to replace this?.
//    [task.digitalOut outputEventName:@"superBlock" withData: blockStatus.superBlock];
    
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
    return @"ASTStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"ASTEndtrial"];
    }
    if (task.behaveMonitor.state > kBehaveStateBlocked) {
        return [task.stateSystem stateNamed:@"ASTFixon"];
    }
    else {
        return nil;
    }
}

@end
