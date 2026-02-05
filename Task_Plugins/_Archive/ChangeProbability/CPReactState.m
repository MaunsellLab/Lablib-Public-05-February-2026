//
//  CPReactState.m
//  Experiment
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CPReactState.h"
#import "CPUtilities.h"

#define kAlpha		((trial.probeSide == trial.relevantSide) ? 10 : 20)
#define kBeta		2.0

@implementation CPReactState

- (void)stateAction;
{
    float prob100;
    NSPoint aziEle;
    
    [stimuli setTargetSpots:YES location:trial.probeSide];
	expireTime = [LLSystemUtil timeFromNow:([[task defaults] integerForKey:CPRespTimeMSKey] -
                                            [[task defaults] integerForKey:CPTooFastMSKey])];
					
// Here we instruct the fake monkey to respond, using appropriate psychophysics.

	prob100 = 100.0 - 100.0 * exp(-exp(log(fabs(blockStatus.changes[trial.changeIndex]) / kAlpha) * kBeta));
    aziEle = [CPUtilities azimuthAndElevationForResp:trial responseType:kCorrectLoc];
    if ((rand() % 100) < prob100) {                         // a successful detection
        if (trial.sideChangeDeg[trial.probeSide] != 0.0) {  // there has been a change
            [[task synthDataDevice] setEyeTargetOn:aziEle]; // saccade to the correct side
        }
	}
    else {                                                 // an unsuccessful detection, make a guess
        if ((rand() % 1000) < 1000 * trial.changeProb) {   //  based on the change probability for this block
            [[task synthDataDevice] setEyeTargetOn:aziEle];
        }
    }
}

- (NSString *)name {

    return @"React";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (![[task defaults] boolForKey:CPFixateKey]) {
        if (keyboardDetect > -1) {                          // reacted
            if (keyboardDetect == trial.probeSide) {
                eotCode = extendedEotCode = (trial.sideChangeDeg[trial.probeSide] != 0.0) ? kEOTCorrect : kEOTWrong;
            }
            else {
                eotCode = kEOTWrong;
                extendedEotCode = kEOTWrongSide;
            }
            NSLog(@"Responded on %@, eotCode %ld", keyboardDetect == 0 ? @"Left" : @"Right", eotCode);
            return [[task stateSystem] stateNamed:@"Endtrial"];
        }
	}
	else {
		if (![CPUtilities inWindow:fixWindow]) { // started a saccade after target onset            
            return [[task stateSystem] stateNamed:@"Saccade"];            
        }
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {				// never reaponded
        eotCode = extendedEotCode = (trial.sideChangeDeg[trial.probeSide] == 0.0) ? kEOTCorrect : kEOTFailed;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    return nil;
}

@end
