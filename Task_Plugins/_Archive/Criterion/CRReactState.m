//
//  CRReactState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CRReactState.h"
#import "CRUtilities.h"

#define kAlpha		2.5
#define kBeta		2.0

@implementation CRReactState

- (void)stateAction;
{

	[[task dataDoc] putEvent:@"react"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CRRespTimeMSKey] -
                    [[task defaults] integerForKey:CRTooFastMSKey]];
}

- (NSString *)name {

    return @"CRReact";
}

- (LLState *)nextState;
{
    long keySelect;
    
	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if (![[task defaults] boolForKey:CRFixateKey]) {        // using the keyboard
        if (keyCode > -1) {                                 // key hit
            keySelect = keyCode - kLeftArrowKey;
            if (keySelect == trial.correctLoc) {
                eotCode = kMyEOTCorrect;
            }
            else {
                eotCode = (trial.validTrial) ? kMyEOTEarlyToInvalid: kMyEOTEarlyToValid;
            }
            NSLog(@"Responded on %@, eotCode %ld", keySelect == 0 ? @"Left" : @"Right", eotCode);
            return [[task stateSystem] stateNamed:@"Endtrial"];
        }
	}
	else {
		if (![CRUtilities inWindow:fixWindow]) {   // started a saccade
			return [[task stateSystem] stateNamed:@"CRSaccade"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kMyEOTMissed;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
    return nil;
}

@end
