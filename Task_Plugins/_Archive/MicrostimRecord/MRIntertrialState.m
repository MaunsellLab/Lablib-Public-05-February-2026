//
//  MRIntertrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MRIntertrialState.h"
#import "UtilityFunctions.h"

@implementation MRIntertrialState

- (void)stateAction;
{
	long stimIndex;

	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MRIntertrialMSKey]];
	eotCode = kMyEOTCorrect;							// default eot code is correct
	brokeDuringStim = NO;				// flag for fixation break during stimulus presentation	
	if ([trialBlock trialsRemaining] == 0) {
		[task setMode:kTaskIdle];					// all blocks have been done
		return;
	}
	stimIndex = [trialBlock nextTrialIndex];
	trial.gaborDurationMS = [[task defaults] integerForKey:MRStimDurationMSKey];
	trial.elecDurationMS = [[task defaults] integerForKey:MRElecDurationMSKey];
	trial.elecOffsetMS = [[task defaults] integerForKey:MRElecOffsetMSKey];
	trial.pulseIndex = stimIndex / [[task defaults] integerForKey:MRNumCurrentAmpKey];
	trial.currentIndex = stimIndex % [[task defaults] integerForKey:MRNumCurrentAmpKey];
	NSLog(@"pulseIndex %d currentIndex %d", trial.pulseIndex, trial.currentIndex);
	trial.currentUA = currentFromIndex(trial.currentIndex);
	trial.frequencyHz = frequencyFromIndex(trial.pulseIndex);
	postBlockStatus();
	[stimTrainDevice setTrainParameters:(StimTrainData *)stimTrainParameters()];	
}

- (NSString *)name {

    return @"MRIntertrial";
}

- (LLState *)nextState;
{
    if ([task mode] == kTaskIdle) {
        eotCode = kMyEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];;
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"MRStarttrial"];
    }
    return nil;
}

@end
