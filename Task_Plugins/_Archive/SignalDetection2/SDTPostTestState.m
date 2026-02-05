//
//  SDTPostTestState
//  SignalDetection2
//
//  Copyright 2006. All rights reserved.
//

#import "SDTPostTestState.h"
#import "SDTUtilities.h"

@implementation SDTPostTestState

- (void)stateAction;
{
    long interstim2MS, jitterPC; // interstim2 never jitters
    
	[[task dataDoc] putEvent:@"postTest"];
    interstim2MS = [[task defaults] integerForKey:SDTInterstim2MSKey];
    jitterPC = [[task defaults] integerForKey:SDTInterstim2JitterPCKey];
    if (jitterPC > 0) {
        interstim2MS *= 1.0 + (rand() % jitterPC) / 100.0;
    }
	expireTime = [LLSystemUtil timeFromNow:interstim2MS];
    if ([[task defaults] boolForKey:SDTDoSoundsKey]) {
        [(NSSound *)[NSSound soundNamed:kStimOnSound] stop];
    }
}

- (NSString *)name;
{
    return @"SDTPostTest";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
	if ([[task defaults] boolForKey:SDTFixateKey]) {
        if (![SDTUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [[task stateSystem] stateNamed:@"SDTSaccade"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTWrong;
        return [[task stateSystem] stateNamed:@"SDTEndtrial"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
        if (currentStimType == kTest1Stim) {
            return [[task stateSystem] stateNamed:@"SDTTest2"];;
        }
        else {
            eotCode = kEOTIgnored;
            return [[task stateSystem] stateNamed:@"SDTEndtrial"];
        }
	}
	else {
		return nil;
    }
}

@end
