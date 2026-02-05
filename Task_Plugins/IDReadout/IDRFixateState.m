//
// IDRFixateState.m
// IDReadout
//
// Copyright 2025-2026 All rights reserved.
//

#import "IDRFixateState.h"
#import "IDRUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation IDRFixateState

- (void)stateAction;
{
	long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kIDRFixateMSKey];
    long jitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kIDRFixateJitterPCKey];
    if (jitterPC > 0) {
        long jitterMS = jitterPC / 100.0 * fixateMS;
        fixateMS += (rand() % (2 * jitterMS)) - jitterMS;
    }
	if (!IDRTask.behaveMonitor.doFreeRun) {				            // fixation required && fixated
        [IDRTask.digitalOut outputEventName:@"fixate" withData:fixateMS];
		[IDRTask.dataDoc putEvent:@"fixate"];
	}
    [IDRTask.stimuli fixSpotAlpha:1.0];
    [IDRTask playSoundNamed:@"fixate"];
	expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name;
{
    return @"IDRFixate";
}

- (LLState *)nextState {

	if (IDRTask.mode == kTaskIdle) {
		return [IDRTask.stateSystem stateNamed:@"IDREndtrial"];
	}
    else if (IDRTask.behaveMonitor.state == kBehaveStateDone) {
        return [IDRTask.stateSystem stateNamed:@"IDREndtrial"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [IDRTask.stateSystem stateNamed:@"IDRStimulate"];
	}
	return nil;
}

@end
