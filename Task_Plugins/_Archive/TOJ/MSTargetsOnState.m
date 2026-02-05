//
//  MSTargetsOnState.m
//  Experiment
//
//  Created by John Maunsell on Fri Feb 13 2004.
//  Copyright (c) 2004. All rights reserved.
//

#import "MSTargetsOnState.h"
#import "UtilityFunctions.h"


@implementation MSTargetsOnState

- (void)stateAction {

	long nontargetContrast = [[task defaults] integerForKey:MSNontargetContrastPCKey];

	[[task dataDoc] putEvent:@"targetsOn"];
	[stimuli setTargets:NO contrast0:(trial.stimulusInterval == 0) ? 100 : nontargetContrast
						contrast1:(trial.stimulusInterval == 1) ? 100 : nontargetContrast];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSTooFastMSKey]];//sma changed to NO so that saccade targets dont show up 
}

- (NSString *)name {

    return @"TargetsOn";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
//	if ([[task defaults] boolForKey:MSFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
//		eotCode = kEOTBroke;
//		return [[task stateSystem] stateNamed:@"Endtrial"];
//	}
	
//	if ([[task defaults] boolForKey:MSLeverRequiredKey] && !touchingLever) {
//		eotCode =kEOTLeverBroke;
//		return [[task stateSystem] stateNamed:@"Endtrial"];
//	}

	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"React"];
	}
	return nil;
}

@end

