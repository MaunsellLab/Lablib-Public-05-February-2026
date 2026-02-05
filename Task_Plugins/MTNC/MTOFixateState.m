//
// MTOFixateState.m
// MTNC
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTOFixateState.h"
#import "MTOUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation MTOFixateState

- (void)stateAction;
{
	long fixDurBase, fixJitterMS;
	long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTOFixateMSKey];
	long fixJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kMTOFixJitterPCKey];
		
    if (fixJitterPC > 0){
        fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
        fixDurBase = fixateMS - fixJitterMS;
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
    return @"MTOFixate";
}

- (LLState *)nextState {

	if (task.mode == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"MTOEndtrial"];
	}
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"MTOEndtrial"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"MTOStimulate"];
	}
	return nil;
}

@end
