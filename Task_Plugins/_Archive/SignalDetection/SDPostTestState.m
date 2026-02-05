//
//  SDPostTestState
//  SignalDetection
//
//  Copyright 2006. All rights reserved.
//

#import "SDPostTestState.h"
#import "SDUtilities.h"

@implementation SDPostTestState

- (void)stateAction;
{
    long interstim2MS, jitterPC; // interstim2 never jitters
    
	[[task dataDoc] putEvent:@"postTest"];
    interstim2MS = [[task defaults] integerForKey:SDInterstim2MSKey];
    jitterPC = [[task defaults] integerForKey:SDInterstim2JitterPCKey];
    if (jitterPC > 0) {
        interstim2MS *= 1.0 + (rand() % jitterPC) / 100.0;
    }
	expireTime = [LLSystemUtil timeFromNow:interstim2MS];
    if ([[task defaults] boolForKey:SDDoSoundsKey]) {
        [(NSSound *)[NSSound soundNamed:kStimOnSound] stop];
    }
}

- (NSString *)name;
{
    return @"SDPostTest";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
	if ([[task defaults] boolForKey:SDFixateKey]) {
        if (![SDUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [[task stateSystem] stateNamed:@"SDSaccade"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTWrong;
        return [[task stateSystem] stateNamed:@"SDEndtrial"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
        if (currentStimType == kTest1Stim) {
            return [[task stateSystem] stateNamed:@"SDTest2"];;
        }
        else {
            eotCode = kEOTIgnored;
            return [[task stateSystem] stateNamed:@"SDEndtrial"];
        }
	}
	else {
		return nil;
    }
}

@end
