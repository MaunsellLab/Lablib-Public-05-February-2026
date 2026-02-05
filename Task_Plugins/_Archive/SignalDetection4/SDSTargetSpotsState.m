//
//  SDSTargetSpotsState
//  SignalDetection4
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDSTargetSpotsState.h"
#import "SDSUtilities.h"

@implementation SDSTargetSpotsState

- (void)stateAction;
{
   long fixOffDelayMS, fixOffDelayJitterPC, fixOffDelayJitterMS;
    
    [task.stimuli setTargetSpots:YES];
    [task.dataDoc putEvent:@"targetSpots"];
    [stimTrainDevice outputDigitalEvent:kTargetOnDigitOutCode withData:(kTargetOnDigitOutCode+1)];
    [task.dataDoc putEvent:@"tooFast"];
    
    //Temporary*SG
    //expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDSFixOffDelayMSKey]];
    
    fixOffDelayMS = [[NSUserDefaults standardUserDefaults] integerForKey:SDSFixOffDelayMSKey];
    fixOffDelayJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:SDSFixOffDelayJitterPCKey];
    if (fixOffDelayMS > 0) {
        if (fixOffDelayJitterPC > 0) {
            fixOffDelayJitterMS = round((fixOffDelayMS * fixOffDelayJitterPC) / 100.0);
            fixOffDelayMS += rand() % (fixOffDelayJitterMS+1);
        }
    }
    expireTime = [LLSystemUtil timeFromNow:fixOffDelayMS];
    [task.dataDoc putEvent:@"fixOffDelayMS" withData:&fixOffDelayMS]; //
    NSLog(@"FixOff Delay (ms): %ld",fixOffDelayMS);
}

- (NSString *)name;
{
    return @"SDSTargetSpots";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSFixateKey]) {
        if (![SDSUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [task.stateSystem stateNamed:@"SDSEndtrial"];
        }
    }
    else if (keyCode != -1) {
        //eotCode = kEOTWrong;
        eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"SDSFixoff"];
    }
    else {
        return nil;
    }
}

@end
