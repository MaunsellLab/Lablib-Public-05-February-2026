//
//  CRStimulate.m
//  Criterion
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CRStimulate.h" 
#import "CRUtilities.h"

@implementation CRStimulate

- (void)stateAction;
{
	[stimuli startStimSequence];
}

- (NSString *)name {

    return @"CRStimulate";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([stimuli targetPresented]) {
		return [[task stateSystem] stateNamed:@"CRTooFast"];
	}
	if ([[task defaults] boolForKey:CRFixateKey]) {
        if (![CRUtilities inWindow:fixWindow]) {
            eotCode = kMyEOTBroke;
            return [[task stateSystem] stateNamed:@"CRSaccade"];
        }
	}
    else if (keyCode != -1) {
        eotCode = ((keyCode - kLeftArrowKey) == trial.attendLoc) ? kMyEOTEarlyToValid : kMyEOTEarlyToInvalid;
        return [[task stateSystem] stateNamed:@"Endtrial"];
    }
	if (![stimuli stimulusOn]) {
		eotCode = kMyEOTCorrect;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
    return nil;
}


@end
