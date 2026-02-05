//
//  MRPoststimState.m
//  MicrostimRecord
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MRPoststimState.h" 

@implementation MRPoststimState

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:0]; // ????? Need the time from the dialog
}

- (NSString *)name {
	
    return @"MRPoststimState";
}

- (LLState *)nextState {
	
	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([[task defaults] boolForKey:MRFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kMyEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTCorrect;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
    return nil;
}


@end
