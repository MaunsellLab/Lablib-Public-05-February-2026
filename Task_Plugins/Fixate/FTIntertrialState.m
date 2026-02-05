//
// FTIntertrialState.m
// Fixate Task
//
// Copyright 2003-2026. All rights reserved.
//

#import "FTIntertrialState.h"
#import <Lablib/LLSystemUtil.h>

@implementation FTIntertrialState

- (void)stateAction {

    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.intertrialMS];
    eotCode = kEOTCorrect;            // Default eot code is correct
    [fixWindow setRadiusDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kFTFixWindowWidthDegKey] / 2.0];
}

- (NSString *)name {

    return @"Intertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskStopping) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"Starttrial"];
    }
    return nil;
}

@end
