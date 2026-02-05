//
// GARFFixateState.m
// GaborARFMap
//
// Copyright 2006-2026 All rights reserved.
//

#import "GARFFixateState.h"
#import "GARFUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation GARFFixateState

- (void)stateAction;
{
	long fixDurBase, fixJitterMS;
	long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kGARFFixateMSKey];
	long fixJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kGARFFixJitterPCKey];
		
    if (fixJitterPC > 0){
        fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
        fixDurBase = fixateMS - fixJitterMS;
        fixateMS = fixDurBase + (rand() % (2 * fixJitterMS + 1));
    }
	if (!task.behaveMonitor.doFreeRun) {				            // fixation required && fixated
        [task.digitalOut outputEventName:@"fixate" withData:fixateMS];
		[[task dataDoc] putEvent:@"fixate"];
	}
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kGARFPlaySoundsKey]) {
        [task playSoundNamed:@"fixate"];
    }
	expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name;
{
    return @"GARFFixate";
}

- (LLState *)nextState {

	if (task.mode == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"GARFEndtrial"];
	}
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"GARFEndtrial"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"GARFStimulate"];
	}
	return nil;
}

@end
