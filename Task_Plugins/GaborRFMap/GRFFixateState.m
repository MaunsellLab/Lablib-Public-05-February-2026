//
// GRFFixateState.m
// GaborRFMap
//
// Copyright 2006-2026 All rights reserved.
//

#import "GRFFixateState.h"
#import "GRFUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation GRFFixateState

- (void)stateAction;
{
	long fixDurBase, fixJitterMS;
	long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kGRFFixateMSKey];
	long fixJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kGRFFixJitterPCKey];
		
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
    return @"GRFFixate";
}

- (LLState *)nextState {

	if (task.mode == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"GRFEndtrial"];
	}
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"GRFEndtrial"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"GRFStimulate"];
	}
	return nil;
}

@end
