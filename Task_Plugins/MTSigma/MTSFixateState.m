//
// MTSFixateState.m
// MTSigma
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTSFixateState.h"
#import "MTSUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation MTSFixateState

- (void)stateAction;
{
	long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTSFixateMSKey];
	long fixJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kMTSFixJitterPCKey];
		
    if (fixJitterPC > 0){
        long fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
        long fixDurBase = fixateMS - fixJitterMS;
        fixateMS = fixDurBase + (rand() % (2 * fixJitterMS + 1));
    }
	if (!task.behaveMonitor.doFreeRun) {				            // fixation required && fixated
        [task.digitalOut outputEventName:@"fixate" withData:fixateMS];
		[[task dataDoc] putEvent:@"fixate"];
	}
    [task playSoundNamed:@"fixate"];
	expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name;
{
    return @"MTSFixate";
}

- (LLState *)nextState {

	if (task.mode == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"MTSEndtrial"];
	}
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"MTSEndtrial"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"MTSStimulate"];
	}
	return nil;
}

@end
