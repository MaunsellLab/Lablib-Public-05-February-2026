//
//  SDTPostSample
//  SignalDetection2
//
//  Copyright 2006. All rights reserved.
//

#import "SDTPostSampleState.h"
#import "SDTUtilities.h"

@implementation SDTPostSampleState

- (void)stateAction;
{
    long interstim1MS, jitterPC;
    
	[[task dataDoc] putEvent:@"postSample"];
    interstim1MS = [[task defaults] integerForKey:SDTInterstim1MSKey];
    jitterPC = [[task defaults] integerForKey:SDTInterstim1JitterPCKey];
    if (jitterPC > 0) {
        interstim1MS *= 1.0 + (rand() % jitterPC) / 100.0;
    }
	expireTime = [LLSystemUtil timeFromNow:interstim1MS];
    if ([[task defaults] boolForKey:SDTDoSoundsKey]) {
        [(NSSound *)[NSSound soundNamed:kStimOnSound] stop];
    }
}

- (NSString *)name;
{
    return @"SDTPostSample";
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
            return [[task stateSystem] stateNamed:@"SDTEndtrial"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        return [[task stateSystem] stateNamed:@"SDTEndtrial"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"SDTTest1"];;
	}
	else {
		return nil;
    }
}

@end
