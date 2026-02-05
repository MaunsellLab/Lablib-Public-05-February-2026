//
// IDKFixateState.m
// IDKernel
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDKFixateState.h"
#import "IDKUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation IDKFixateState

- (void)stateAction;
{
	long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kIDKFixateMSKey];
    long jitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kIDKFixateJitterPCKey];
    if (jitterPC > 0) {
        long jitterMS = jitterPC / 100.0 * fixateMS;
        fixateMS += (rand() % (2 * jitterMS)) - jitterMS;
    }
	if (!IDKTask.behaveMonitor.doFreeRun) {				            // fixation required && fixated
        [IDKTask.digitalOut outputEventName:@"fixate" withData:fixateMS];
		[IDKTask.dataDoc putEvent:@"fixate"];
	}
    [IDKTask.stimuli fixSpotAlpha:1.0];
    [IDKTask playSoundNamed:@"fixate"];
	expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name;
{
    return @"IDKFixate";
}

- (LLState *)nextState {

	if (IDKTask.mode == kTaskIdle) {
		return [IDKTask.stateSystem stateNamed:@"IDKEndtrial"];
	}
    else if (IDKTask.behaveMonitor.state == kBehaveStateDone) {
        return [IDKTask.stateSystem stateNamed:@"IDKEndtrial"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [IDKTask.stateSystem stateNamed:@"IDKStimulate"];
	}
	return nil;
}

@end
