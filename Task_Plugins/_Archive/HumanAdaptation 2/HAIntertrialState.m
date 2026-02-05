//
//  HAIntertrialState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "HAIntertrialState.h"
#import "UtilityFunctions.h"

#define kMaxTrialLetter			100
#define kMinTrialLetter			1

@implementation HAIntertrialState

- (void)stateAction {
	
	short index, minLetter, maxLetter, prob1000ths, meanTargetMS, minTargetMS, maxTargetMS;
	double letterRateHz;
	
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:HAIntertrialMSKey]];
	eotCode = kEOTCorrect;				// Default eot code is correct
	brokeDuringStim = NO;				// flag for fixation break during stimulus presentation	
	
	meanTargetMS = [[task defaults] integerForKey: HAMeanTargetMSKey];
	minTargetMS = [[task defaults] integerForKey: HAMinTargetMSKey];
	maxTargetMS = [[task defaults] integerForKey: HAMaxTargetMSKey];
	letterRateHz = [[task defaults] floatForKey: HAStimulationHzKey];
	
	prob1000ths = 1000.0 / (meanTargetMS / 1000.0 * letterRateHz);
	maxLetter = MIN(kMaxTrialLetter, maxTargetMS / 1000.0 * letterRateHz);
	minLetter = MAX(kMinTrialLetter, minTargetMS / 1000.0 * letterRateHz);
	for (index = minLetter - 1; index < maxLetter - 1; index++) {
		if ((rand() % 1000) < prob1000ths) {
			break;
		}
	}
	trial.targetCount = index + 1;
	NSLog(@"blocksRemaining %d", [trialBlock blocksRemaining]);
	if ([trialBlock blocksRemaining] <= 0) {		// no trials remaining
		[task setMode:kTaskIdle];
		return;
	}
	
	trial.stimulusType = [[task defaults] integerForKey:HAStimTypeKey];
	NSLog(@"trial.stimulusType %d", trial.stimulusType);
	
// update the fixtation windows

    [fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:HAFixWindowWidthDegKey]];
}

- (NSString *)name {

    return @"Intertrial";
}

- (LLState *)nextState {

    if ([task mode] == kTaskIdle) {
        eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"Starttrial"];
    }
    return nil;
}

@end
