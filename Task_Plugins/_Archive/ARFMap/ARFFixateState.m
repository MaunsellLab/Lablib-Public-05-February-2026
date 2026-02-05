//
// ARFFixateState.m
//
// Copyright 2003-2025. All rights reserved.
//

#import "ARFFixateState.h"
#import "ARFUtilities.h"
#import "ARFDigitalOut.h"

@implementation ARFFixateState

- (void)stateAction {

    keyCode = -1;
    long fixJitterMS;
    long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:ARFFixateMSKey];
    long fixJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:ARFFixateJitterPCKey];
    
    if ([[NSUserDefaults standardUserDefaults] boolForKey:ARFDoSoundsKey]) {
        [[NSSound soundNamed:@"fixate"] setVolume:0.3];
        [[NSSound soundNamed:@"fixate"] play];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:ARFDoFixateKey]) {				// fixation required && fixated
        //[digitalOut outputEvent:kFixateDigitOutCode withData:(kFixateDigitOutCode+1)];
        [stimTrainDevice outputDigitalEvent:kFixateDigitOutCode withData:(kFixateDigitOutCode+1)];
        [[task dataDoc] putEvent:@"fixate"];
        [scheduler schedule:@selector(updateCalibration) toTarget:self withObject:nil
                    delayMS:fixateMS * 0.8];
    }
    if (fixJitterPC > 0){
        fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
        fixateMS += arc4random() % (fixJitterMS + 1);
    }
    expireTime = [LLSystemUtil timeFromNow:fixateMS];
    NSLog(@"State: ARFFixate");
    
}

- (NSString *)name {

    //return @"ARFMap";
    return @"ARFFixate";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"ARFEndtrial"];
	}
	if ([[NSUserDefaults standardUserDefaults] boolForKey:ARFDoFixateKey] && ![ARFUtilities inWindow:fixWindow]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"ARFEndtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		//eotCode = kEOTCorrect;
		return [[task stateSystem] stateNamed:@"ARFStimulate"];
	}
	return nil;
}

- (void)updateCalibration;
{
    long eyeIndex;
    
    for (eyeIndex = kLeftEye; eyeIndex < kEyes; eyeIndex++) {
        if ([fixWindow inWindowDeg:([task currentEyesDeg])[eyeIndex]]) {
            [[task eyeCalibrator] updateCalibration:([task currentEyesDeg])[eyeIndex] forEye:eyeIndex];
        }
    }
}

@end
