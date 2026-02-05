//
// SDTSaccadeState.m
// Signal Detection 5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDTSaccadeState.h"
#import "SDTUtilities.h"

@implementation SDTSaccadeState

- (void)stateAction {

    [task.dataDoc putEvent:@"saccade"];
    [task.digitalOut outputEventName:@"saccade" withData:0];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kSDTSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"SDTSaccade";
}

- (LLState *)nextState;
{    
    if ([LLSystemUtil timeIsPast:expireTime]) {
        //return [task.stateSystem stateNamed:@"SDTEndtrial"];
        return [task.stateSystem stateNamed:@"SDTPostSaccade"];
    }
    return nil;
}

@end
