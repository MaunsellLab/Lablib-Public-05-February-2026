//
//  MTCFixateState.m
//  MTCAN
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTCFixateState.h"
#import "MTCUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation MTCFixateState

- (void)stateAction;
{
	long fixDurBase, fixJitterMS;
	long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTCFixateMSKey];
	long fixJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kMTCFixJitterPCKey];
		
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
    return @"MTCFixate";
}

- (LLState *)nextState {

	if (task.mode == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"MTCEndtrial"];
	}
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"MTCEndtrial"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"MTCStimulate"];
	}
	return nil;
}

@end
