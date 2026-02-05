//
// PRFPrestimState.m
// PlaidRFMap
//
// Copyright 2006-2025 All rights reserved.
//

#import "PRFPoststimState.h"

@implementation PRFPoststimState

- (void)stateAction;
{
    long poststimMS, poststimJitterMS;

	[[task dataDoc] putEvent:@"postStimulus"];
    poststimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kPRFPoststimMSKey];
    poststimJitterMS = poststimMS * [[NSUserDefaults standardUserDefaults] integerForKey:kPRFPoststimJitterPCKey]
                                                                                                                / 100.0;
    if (poststimJitterMS > 0) {
        expireTime = [LLSystemUtil timeFromNow:poststimMS + (rand() % poststimJitterMS)];
    }
    else {
        expireTime = [LLSystemUtil timeFromNow:poststimMS];
    }
    [task.synthDataDevice setSpikeRateHz:kSpontSynthRate atTime:[LLSystemUtil getTimeS]];
}

- (NSString *)name;
{
    return @"PRFPoststim";
}

- (LLState *)nextState;
{
	if (task.mode == kTaskIdle) {
		eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"Endtrial"];
	}
	return nil;
}

@end
