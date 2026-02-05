//
//  OPTest2State
//  OptiPulse
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OPTest2State.h" 
#import "OPUtilities.h"

@implementation OPTest2State

- (void)stateAction;
{
	[stimuli presentStimulus:(currentStimType = kTest2Stim)];
//    if ([[task defaults] boolForKey:OPDoSoundsKey]) {
//        [[NSSound soundNamed:kStimOnSound] play];
//    }
}

- (NSString *)name {
    
    return @"OPTest2";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"OPEndtrial"];;
	}
    return [[task stateSystem] stateNamed:@"OPTooFast"];
}

@end
