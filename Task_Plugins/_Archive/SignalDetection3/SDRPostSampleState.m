//
//  SDRPostSample
//  SignalDetection3
//
//  Copyright 2006. All rights reserved.
//

#import "SDRPostSampleState.h"
#import "SDRUtilities.h"

@implementation SDRPostSampleState

- (void)stateAction;
{
    long interstim1MS, jitterPC;
    
	[[task dataDoc] putEvent:@"postSample"];
    interstim1MS = [[task defaults] integerForKey:SDRInterstim1MSKey];
    jitterPC = [[task defaults] integerForKey:SDRInterstim1JitterPCKey];
    if (jitterPC > 0) {
        interstim1MS *= 1.0 + (rand() % jitterPC) / 100.0;
    }
	expireTime = [LLSystemUtil timeFromNow:interstim1MS];
    if ([[task defaults] boolForKey:SDRDoSoundsKey]) {
        [(NSSound *)[NSSound soundNamed:kStimOnSound] stop];
    }
}

- (NSString *)name;
{
    return @"SDRPostSample";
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
            return [[task stateSystem] stateNamed:@"SDREndtrial"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        return [[task stateSystem] stateNamed:@"SDREndtrial"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"SDRTest1"];;
	}
	else {
		return nil;
    }
}

@end
