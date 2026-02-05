//
//  SDPostSample
//  SignalDetection
//
//  Copyright 2006. All rights reserved.
//

#import "SDPostSampleState.h"
#import "SDUtilities.h"

@implementation SDPostSampleState

- (void)stateAction;
{
    long interstim1MS, jitterPC;
    
	[[task dataDoc] putEvent:@"postSample"];
    interstim1MS = [[task defaults] integerForKey:SDInterstim1MSKey];
    jitterPC = [[task defaults] integerForKey:SDInterstim1JitterPCKey];
    if (jitterPC > 0) {
        interstim1MS *= 1.0 + (rand() % jitterPC) / 100.0;
    }
	expireTime = [LLSystemUtil timeFromNow:interstim1MS];
    if ([[task defaults] boolForKey:SDDoSoundsKey]) {
        [(NSSound *)[NSSound soundNamed:kStimOnSound] stop];
    }
}

- (NSString *)name;
{
    return @"SDPostSample";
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
            return [[task stateSystem] stateNamed:@"SDEndtrial"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        return [[task stateSystem] stateNamed:@"SDEndtrial"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"SDTest1"];;
	}
	else {
		return nil;
    }
}

@end
