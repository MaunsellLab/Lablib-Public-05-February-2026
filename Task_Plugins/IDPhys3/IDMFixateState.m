//
// IDMFixateState.m
// IDPhys3
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDMFixateState.h"
#import "IDMUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation IDMFixateState

- (void)stateAction;
{
	long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kIDMFixateMSKey];
    long jitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kIDMFixateJitterPCKey];
    if (jitterPC > 0) {
        long jitterMS = jitterPC / 100.0 * fixateMS;
        fixateMS += (rand() % (2 * jitterMS)) - jitterMS;
    }
	if (!IDMTask.behaveMonitor.doFreeRun) {				            // fixation required && fixated
        [IDMTask.digitalOut outputEventName:@"fixate" withData:fixateMS];
		[IDMTask.dataDoc putEvent:@"fixate"];
	}
    [IDMTask.stimuli fixSpotAlpha:1.0];
    [IDMTask playSoundNamed:@"fixate"];
	expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name;
{
    return @"IDMFixate";
}

- (LLState *)nextState {

	if (IDMTask.mode == kTaskIdle) {
		return [IDMTask.stateSystem stateNamed:@"IDMEndtrial"];
	}
    else if (IDMTask.behaveMonitor.state == kBehaveStateDone) {
        return [IDMTask.stateSystem stateNamed:@"IDMEndtrial"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [IDMTask.stateSystem stateNamed:@"IDMStimulate"];
	}
	return nil;
}

@end
