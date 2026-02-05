//
//  PDPostTestState
//  PrefrontalDetection
//
//  Copyright 2006. All rights reserved.
//

#import "PDPostTestState.h"
#import "PDUtilities.h"

@implementation PDPostTestState

- (void)stateAction;
{
    long interstim2MS, jitterPC, test1DurMS, tooFastMS, respTimeMS, timeRespEndsMS;
    
	[[task dataDoc] putEvent:@"postTest"];
    interstim2MS = [[task defaults] integerForKey:PDInterstim2MSKey];
    jitterPC = [[task defaults] integerForKey:PDInterstim2JitterPCKey];
    if (jitterPC > 0) {
        interstim2MS *= 1.0 + (rand() % (jitterPC+1)) / 100.0;
    }
	expireTime = [LLSystemUtil timeFromNow:interstim2MS];
    
    // "timeRespEndsMS" is the time at which the reaction time epoch ends within PDPostTestState
    test1DurMS = [[task defaults] integerForKey:PDTestMSKey]; // test1 never jitters
    tooFastMS = [[task defaults] integerForKey:PDTooFastMSKey];
    respTimeMS = [[task defaults] integerForKey:PDRespTimeMSKey];
    
    timeRespEndsMS = respTimeMS - test1DurMS;
    if (timeRespEndsMS < 0) {
        timeRespEndsMS = 0;
    }
    if (timeRespEndsMS > interstim2MS) { // So that the reaction time window does not extend into test2; should really be an error
        timeRespEndsMS = interstim2MS;
    }
    timeRespEnds = [LLSystemUtil timeFromNow:timeRespEndsMS];
}

- (NSString *)name;
{
    return @"PDPostTest";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
    
    if ([[task defaults] boolForKey:PDFixateKey]) {
        if (![PDUtilities inWindow:fixWindow]) {
            if ([LLSystemUtil timeIsPast:timeRespEnds]) {
                isSaccadeEarly = YES;
                NSLog(@"isSaccadeEarly = YES");
                return [[task stateSystem] stateNamed:@"PDSaccade"];
            } else {
                isSaccadeWrong = YES; // Remainder: We are in PDPostTestState only if it is a match trial
                NSLog(@"isSaccadeWrong = YES");
                return [[task stateSystem] stateNamed:@"PDSaccade"];
            }
        }
    }
    else if (keyCode != -1) {
        if ([LLSystemUtil timeIsPast:timeRespEnds]) {
            eotCode = kEOTBroke;
        } else {
            eotCode = kEOTWrong;
        }
        return [[task stateSystem] stateNamed:@"PDEndtrial"];
    }

	if ([LLSystemUtil timeIsPast:expireTime]) {
        if (currentStimType == kTest1Stim) {
            return [[task stateSystem] stateNamed:@"PDTest2"];;
        }
        else {
            eotCode = kEOTIgnored;
            return [[task stateSystem] stateNamed:@"PDEndtrial"];
        }
	}
	else {
		return nil;
    }
}

@end
