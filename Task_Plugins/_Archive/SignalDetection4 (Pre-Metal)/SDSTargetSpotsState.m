//
//  SDSTargetSpotsState
//  SignalDetection4
//
//  Copyright 2006-2020 All rights reserved.
//

#import "SDSTargetSpotsState.h"
//#import "SDSDigitalOut.h"
#import "SDSUtilities.h"

@implementation SDSTargetSpotsState

- (void)stateAction;
{
   long fixOffDelayMS, fixOffDelayJitterPC, fixOffDelayJitterMS;
    

    //expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:kSDSFixOffDelayMSKey]];
    
    [task.stimuli setTargetSpots:YES];
    fixOffDelayMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSFixOffDelayMSKey];
    fixOffDelayJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSFixOffDelayJitterPCKey];
    if (fixOffDelayMS > 0) {
        if (fixOffDelayJitterPC > 0) {
            fixOffDelayJitterMS = round((fixOffDelayMS * fixOffDelayJitterPC) / 100.0);
            fixOffDelayMS += rand() % (fixOffDelayJitterMS+1);
        }
    }
    [task.dataDoc putEvent:@"fixOffDelayMS" withData:&fixOffDelayMS];
    expireTime = [LLSystemUtil timeFromNow:fixOffDelayMS];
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
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDSFixateKey]) {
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
