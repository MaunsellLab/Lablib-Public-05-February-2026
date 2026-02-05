//
//  PDTest2State
//  PrefrontalDetection
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDTest2State.h" 
#import "PDUtilities.h"

@implementation PDTest2State

- (void)stateAction;
{
	[stimuli presentStimulus:(currentStimType = kTest2Stim)];
}

- (NSString *)name {
    
    return @"PDTest2";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
    return [[task stateSystem] stateNamed:@"PDTooFast"];
}

@end
