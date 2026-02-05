//
//  HATargetsOnState.m
//  Experiment
//
//  Created by John Maunsell on Fri Feb 13 2004.
//  Copyright (c) 2004. All rights reserved.
//

#import "HATargetsOnState.h"
#import "UtilityFunctions.h"


@implementation HATargetsOnState

- (void)stateAction {

	//long nontargetContrast = [[task defaults] integerForKey:HANontargetContrastPCKey];

	[[task dataDoc] putEvent:@"targetsOn"];
	//[stimuli setTargets:YES contrast0:(trial.stimulusInterval == 0) ? 100 : nontargetContrast
	//				contrast1:(trial.stimulusInterval == 1) ? 100 : nontargetContrast];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:HATooFastMSKey]];
}

- (NSString *)name {

    return @"TargetsOn";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return stateSystem->endtrial;
	}
	if ([[task defaults] boolForKey:HAFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return stateSystem->endtrial;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return stateSystem->react;
	}
	return nil;
}

@end
