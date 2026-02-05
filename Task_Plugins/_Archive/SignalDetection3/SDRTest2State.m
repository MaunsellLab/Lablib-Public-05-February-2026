//
//  SDRTest2State
//  SignalDetection3
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDRTest2State.h" 
#import "SDRUtilities.h"

@implementation SDRTest2State

- (void)stateAction;
{
	[stimuli presentStimulus:(currentStimType = kTest2Stim)];
//    if ([[task defaults] boolForKey:SDRDoSoundsKey]) {
//        [[NSSound soundNamed:kStimOnSound] play];
//    }
}

- (NSString *)name {
    
    return @"SDRTest2";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDREndtrial"];;
	}
    return [[task stateSystem] stateNamed:@"SDRTooFast"];
}

@end
