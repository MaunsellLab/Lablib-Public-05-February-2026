//
// IDPFixateState.m
// IDPsych
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDPFixateState.h"
#import "IDPUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation IDPFixateState

- (void)stateAction;
{
	long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kIDPFixateMSKey];
		
	if (!task.behaveMonitor.doFreeRun) {				            // fixation required && fixated
        [task.digitalOut outputEventName:@"fixate" withData:fixateMS];
		[[task dataDoc] putEvent:@"fixate"];
	}
    task.stimuli.fixSpot.foreColor = [NSColor whiteColor];
    [task playSoundNamed:@"fixate"];
	expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name;
{
    return @"IDPFixate";
}

- (LLState *)nextState {

	if (task.mode == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"IDPEndtrial"];
	}
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"IDPEndtrial"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"IDPStimulate"];
	}
	return nil;
}

@end
