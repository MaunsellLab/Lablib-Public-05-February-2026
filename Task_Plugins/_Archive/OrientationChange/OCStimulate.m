//
//  OCStimulate.m
//  OrientationChange
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCStimulate.h" 

@implementation OCStimulate

- (void)stateAction;
{
	[stimuli startStimSequence];
    if (trial.targetOnTimeMS > 0) {
        trialEndTimeS = [NSDate timeIntervalSinceReferenceDate] + (trial.targetOnTimeMS + 250.0) / 1000.0;
    }
}

- (NSString *)name {

    return @"OCStimulate";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {                 // quit
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([stimuli targetPresented]) {                // target has been presented
		return [[task stateSystem] stateNamed:@"OCTooFast"];
	}
	if ([[task defaults] boolForKey:OCFixateKey]) {
        if (brokeFixation(fixWindow, fixStartDeg)) {
            eotCode = kMyEOTBroke;                      // left fixation window early, go find out where subject went
            return [[task stateSystem] stateNamed:@"OCSaccade"];
        }
	}
    else {
        if (keyboardDetect > -1) {
            eotCode = kMyEOTEarlyToValid;
            return [[task stateSystem] stateNamed:@"Endtrial"];
        }
    }
	if (![stimuli stimulusOn]) {                    // catch trial
		eotCode = kMyEOTCorrect;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
    return nil;
}


@end
