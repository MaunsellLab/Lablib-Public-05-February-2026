//
//  SDTest1State
//  SignalDetection
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTest1State.h" 
#import "SDUtilities.h"

@implementation SDTest1State

- (void)stateAction;
{
	LLGabor *gabor;

	[stimuli presentStimulus:(currentStimType = kTest1Stim)];
//    if ([[task defaults] boolForKey:SDDoSoundsKey]) {
//        [[NSSound soundNamed:kStimOnSound] play];
//    }
    if (trial.matchTrial) {            // Force some fake monkey false alarms
        
    }
	if ((rand() % 100) < kFAProb * 100.0) {
		gabor = (trial.validTrial) ? [stimuli gaborWithIndex:trial.attendLoc] :
                        [stimuli gaborWithIndex:(1 - trial.attendLoc)];
		[[task synthDataDevice] setEyeTargetOn:NSMakePoint([gabor azimuthDeg], [gabor elevationDeg])];
	}

}

- (NSString *)name {

    return @"SDTest1";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
	if (!trial.matchTrial) {
		return [[task stateSystem] stateNamed:@"SDTooFast"];
	}
	if ([[task defaults] boolForKey:SDFixateKey]) {
        if (![SDUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [[task stateSystem] stateNamed:@"SDSaccade"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTWrong;
        return [[task stateSystem] stateNamed:@"SDEndtrial"];
    }
	if (![stimuli stimulusOn]) {
		return [[task stateSystem] stateNamed:@"SDPostTest"];;
	}
    return nil;
}


@end
