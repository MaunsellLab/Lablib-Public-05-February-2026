//
//  SDRPostTestState
//  SignalDetection3
//
//  Copyright 2006. All rights reserved.
//

#import "SDRPostTestState.h"
#import "SDRUtilities.h"

@implementation SDRPostTestState

- (void)stateAction;
{
    long interstim2MS, jitterPC; // interstim2 never jitters
    
	[[task dataDoc] putEvent:@"postTest"];
    interstim2MS = [[task defaults] integerForKey:SDRInterstim2MSKey];
    jitterPC = [[task defaults] integerForKey:SDRInterstim2JitterPCKey];
    if (jitterPC > 0) {
        interstim2MS *= 1.0 + (rand() % jitterPC) / 100.0;
    }
	expireTime = [LLSystemUtil timeFromNow:interstim2MS];
    if ([[task defaults] boolForKey:SDRDoSoundsKey]) {
        [(NSSound *)[NSSound soundNamed:kStimOnSound] stop];
    }
}

- (NSString *)name;
{
    return @"SDRPostTest";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDREndtrial"];;
	}
	if ([[task defaults] boolForKey:SDRFixateKey]) {
        if (![SDRUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [[task stateSystem] stateNamed:@"SDRSaccade"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTWrong;
        return [[task stateSystem] stateNamed:@"SDREndtrial"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
        if (currentStimType == kTest1Stim) {
            return [[task stateSystem] stateNamed:@"SDRTest2"];;
        }
        else {
            eotCode = kEOTIgnored;
            return [[task stateSystem] stateNamed:@"SDREndtrial"];
        }
	}
	else {
		return nil;
    }
}

@end
