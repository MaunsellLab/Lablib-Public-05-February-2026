//
// MTDFixateState.m
// MTND
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTDFixateState.h"
#import "MTDUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation MTDFixateState

- (void)stateAction;
{
	long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTDFixateMSKey];
	long fixJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kMTDFixJitterPCKey];
		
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
    return @"MTDFixate";
}

- (LLState *)nextState {

	if (task.mode == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"MTDEndtrial"];
	}
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"MTDEndtrial"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"MTDStimulate"];
	}
	return nil;
}

@end
