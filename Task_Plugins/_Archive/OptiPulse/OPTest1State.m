//
//  OPTest1State
//  OptiPulse
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OPTest1State.h" 
#import "OPUtilities.h"

@implementation OPTest1State

- (void)stateAction;
{
	LLGabor *gabor;

	[stimuli presentStimulus:(currentStimType = kTest1Stim)];
//    if ([[task defaults] boolForKey:OPDoSoundsKey]) {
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

    return @"OPTest1";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"OPEndtrial"];;
	}
	if (!trial.matchTrial) {
		return [[task stateSystem] stateNamed:@"OPTooFast"];
	}
	if ([[task defaults] boolForKey:OPFixateKey]) {
        if (![OPUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [[task stateSystem] stateNamed:@"OPSaccade"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTWrong;
        return [[task stateSystem] stateNamed:@"OPEndtrial"];
    }
	if (![stimuli stimulusOn]) {
		return [[task stateSystem] stateNamed:@"OPPostTest"];;
	}
    return nil;
}


@end
