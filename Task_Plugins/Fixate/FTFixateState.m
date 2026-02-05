//
// FTFixateState.m
//
// Copyright 2003-2026. All rights reserved.
//

#import "FTFixateState.h"
#import "FTUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation FTFixateState

- (void)stateAction;
{
    long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kFTFixateMSKey];
    long fixateJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kFTFixateJitterPCKey];
    
    [task.dataDoc putEvent:@"fixate"];
    [task playSoundNamed:@"fixate"];
    if (fixateJitterPC > 0) {
        fixateMS *= 1 + fixateJitterPC/100;
    }
    expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name {

    return @"Fixate";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    return nil;
}

@end
