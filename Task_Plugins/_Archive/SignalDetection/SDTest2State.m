//
//  SDTest2State
//  SignalDetection
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTest2State.h" 
#import "SDUtilities.h"

@implementation SDTest2State

- (void)stateAction;
{
	[stimuli presentStimulus:(currentStimType = kTest2Stim)];
//    if ([[task defaults] boolForKey:SDDoSoundsKey]) {
//        [[NSSound soundNamed:kStimOnSound] play];
//    }
}

- (NSString *)name {
    
    return @"SDTest2";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
    return [[task stateSystem] stateNamed:@"SDTooFast"];
}

@end
