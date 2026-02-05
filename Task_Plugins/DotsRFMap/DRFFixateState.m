//
// DRFFixateState.m
// DotsRFMap
//
// Copyright 2006-2026 All rights reserved.
//

#import "DRFFixateState.h"
#import "DRFUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation DRFFixateState

- (void)stateAction;
{
	if (!task.behaveMonitor.doFreeRun) {				            // fixation required && fixated
        [task.digitalOut outputEventName:@"fixate" withData:task.trial.preStimMS];
		[[task dataDoc] putEvent:@"fixate"];
	}
    [task playSoundNamed:@"fixate"];
	expireTime = [LLSystemUtil timeFromNow:task.trial.preStimMS];
}

- (NSString *)name;
{
    return @"DRFFixate";
}

- (LLState *)nextState {

	if (task.mode == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"DRFEndtrial"];
	}
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"DRFEndtrial"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"DRFStimulate"];
	}
	return nil;
}

@end
