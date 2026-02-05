//
//  SDSTestState
//  SignalDetection4
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDSTestState.h" 
#import "SDSUtilities.h"

@implementation SDSTestState

long targetSpotDelayMS, targetSpotDelayJitterPC, targetSpotDelayJitterMS;

- (void)stateAction;
{
    LLGabor *gabor;
    
    targetSpotDelayMS = [[NSUserDefaults standardUserDefaults] integerForKey:SDSTargetSpotDelayMSKey];
    targetSpotDelayJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:SDSTargetSpotDelayJitterPCKey];

    if (targetSpotDelayMS > 0) {
        if (targetSpotDelayJitterPC > 0) {
            targetSpotDelayJitterMS = round((targetSpotDelayMS * targetSpotDelayJitterPC) / 100.0);
            targetSpotDelayMS += rand() % (targetSpotDelayJitterMS+1);
        }
        expireTime = [LLSystemUtil timeFromNow:targetSpotDelayMS];
    }
    [task.dataDoc putEvent:@"targetSpotDelayMS" withData:&targetSpotDelayMS];
    [task.stimuli presentStimulus:(currentStimType = kTestStim)];
    if ((rand() % 100) < kFAProb * 100.0) {     // Force some fake monkey false alarms
        gabor = (trial.validTrial) ? [task.stimuli gaborWithIndex:trial.attendLoc] :
                        [task.stimuli gaborWithIndex:(1 - trial.attendLoc)];
        [task.synthDataDevice setEyeTargetOn:NSMakePoint(gabor.azimuthDeg, gabor.elevationDeg)];
    }
}

- (NSString *)name {

    return @"SDSTest";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if (targetSpotDelayMS == 0 || [LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"SDSTargetSpots"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSFixateKey]) {
        if (![SDSUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [task.stateSystem stateNamed:@"SDSEndtrial"];
        }
    }
    if (keyCode != -1) {
        //eotCode = kEOTWrong;
        eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    return nil;
}

@end
