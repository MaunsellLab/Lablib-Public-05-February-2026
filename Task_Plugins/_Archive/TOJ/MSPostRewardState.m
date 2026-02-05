//
//  MSPostRewardState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved. trial.SOAMS
//

#import "MSPostRewardState.h"
#import "MSStateSystem.h" 
#import "UtilityFunctions.h"
@implementation MSPostRewardState

- (void)stateAction {


	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSPostRewardFixPointOnMSKey]];
							
	

}

- (NSString *)name {

    return @"PostReward";
}

- (LLState *)nextState {
	

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	

	if  ([LLSystemUtil timeIsPast:expireTime] ) {
	//	 && [fixWindow inWindowDeg:[task currentEyeDeg]] )  {
	//	[task performSelector:@selector(doJuice:) withObject:self];

		return [[task stateSystem] stateNamed:@"Intertrial"];
	}

    return nil;
}

@end
