//
//  SDTTest2State
//  SignalDetection2
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTTest2State.h" 
#import "SDTUtilities.h"

@implementation SDTTest2State

- (void)stateAction;
{
	[stimuli presentStimulus:(currentStimType = kTest2Stim)];
//    if ([[task defaults] boolForKey:SDTDoSoundsKey]) {
//        [[NSSound soundNamed:kStimOnSound] play];
//    }
}

- (NSString *)name {
    
    return @"SDTTest2";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
    return [[task stateSystem] stateNamed:@"SDTTooFast"];
}

@end
