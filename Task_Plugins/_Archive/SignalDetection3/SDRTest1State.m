//
//  SDRTest1State
//  SignalDetection3
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDRTest1State.h" 
#import "SDRUtilities.h"

@implementation SDRTest1State

- (void)stateAction;
{
	LLGabor *gabor;

	[stimuli presentStimulus:(currentStimType = kTest1Stim)];
//    if ([[task defaults] boolForKey:SDRDoSoundsKey]) {
//        [[NSSound soundNamed:kStimOnSound] play];
//    }
//    if (trial.matchTrial) {
//        
//    }
	if ((rand() % 100) < kFAProb * 100.0) {     // Force some fake monkey false alarms
		gabor = (trial.validTrial) ? [stimuli gaborWithIndex:trial.attendLoc] :
                        [stimuli gaborWithIndex:(1 - trial.attendLoc)];
		[[task synthDataDevice] setEyeTargetOn:NSMakePoint([gabor azimuthDeg], [gabor elevationDeg])];
	}

}

- (NSString *)name {

    return @"SDRTest1";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDREndtrial"];;
	}
	if (!trial.matchTrial) {
		return [[task stateSystem] stateNamed:@"SDRTooFast"];
	}
	if ([[task defaults] boolForKey:SDRFixateKey]) {
        if (![SDRUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [[task stateSystem] stateNamed:@"SDRSaccade"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTWrong;
        return [[task stateSystem] stateNamed:@"SDREndtrial"];
    }
	if (![stimuli stimulusOn]) {
		return [[task stateSystem] stateNamed:@"SDRPostTest"];;
	}
    return nil;
}


@end
