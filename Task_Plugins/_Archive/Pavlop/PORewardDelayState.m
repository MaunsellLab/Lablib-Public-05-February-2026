//
// PORewardDelayState.m
// Pavlop
// Copyright 2016-2025 All rights reserved.
//

#import "PORewardDelayState.h"
#import "POUtilities.h"

@implementation PORewardDelayState

- (void)stateAction;
{
    long rewardDelayMS = [[NSUserDefaults standardUserDefaults] integerForKey:kPORewardDelayMS];
    [task.dataDoc putEvent:@"rewardDelayMS" withData:&rewardDelayMS];
    expireTime = [LLSystemUtil timeFromNow:rewardDelayMS];
}

- (NSString *)name;
{
    return @"PORewardDelay";
}

- (LLState *)nextState;
{
    if ((task.mode == kTaskIdle) || [LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"POEndtrial"];
    }
    return nil;
}

@end
