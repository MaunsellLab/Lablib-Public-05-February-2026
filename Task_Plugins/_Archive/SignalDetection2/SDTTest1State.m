//
//  SDTTest1State
//  SignalDetection2
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTTest1State.h" 
#import "SDTUtilities.h"

@implementation SDTTest1State

- (void)stateAction;
{
	LLGabor *gabor;

	[stimuli presentStimulus:(currentStimType = kTest1Stim)];
//    if ([[task defaults] boolForKey:SDTDoSoundsKey]) {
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

    return @"SDTTest1";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
	if (!trial.matchTrial) {
		return [[task stateSystem] stateNamed:@"SDTTooFast"];
	}
	if ([[task defaults] boolForKey:SDTFixateKey]) {
        if (![SDTUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [[task stateSystem] stateNamed:@"SDTSaccade"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTWrong;
        return [[task stateSystem] stateNamed:@"SDTEndtrial"];
    }
	if (![stimuli stimulusOn]) {
		return [[task stateSystem] stateNamed:@"SDTPostTest"];;
	}
    return nil;
}


@end
