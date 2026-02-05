//
//  MTNFixateState.m
//  MTNAN
//
//  Copyright 2006-2022 All rights reserved.
//

#import "MTNFixateState.h"
#import "MTNUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation MTNFixateState

- (void)stateAction;
{
	long fixDurBase, fixJitterMS;
	long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTNFixateMSKey];
	long fixJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kMTNFixJitterPCKey];
		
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
    return @"MTNFixate";
}

- (LLState *)nextState {

	if (task.mode == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"MTNEndtrial"];
	}
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"MTNEndtrial"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"MTNStimulate"];
	}
	return nil;
}

@end
