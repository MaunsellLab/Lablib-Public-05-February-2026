//
//  PDTest1State
//  PrefrontalDetection
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDTest1State.h" 
#import "PDUtilities.h"

@implementation PDTest1State

- (void)stateAction;
{
	LLGabor *gabor;

	[stimuli presentStimulus:(currentStimType = kTest1Stim)];
    expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:PDTooFastMSKey]];
    
    // Force some fake monkey false alarms
    if (trial.matchTrial) {
        if ((rand() % 100) < kFAProb * 100.0) {
            gabor = (trial.validTrial) ? [stimuli gaborWithIndex:trial.attendLoc] :
            [stimuli gaborWithIndex:(1 - trial.attendLoc)];
            [[task synthDataDevice] setEyeTargetOn:NSMakePoint([gabor azimuthDeg], [gabor elevationDeg])];
        }
    }
}

- (NSString *)name {

    return @"PDTest1";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
	if (!trial.matchTrial) {
		return [[task stateSystem] stateNamed:@"PDTooFast"];
	}
	if ([[task defaults] boolForKey:PDFixateKey]) {
        if (![PDUtilities inWindow:fixWindow]) {
//            eotCode = kEOTBroke;
            if ([LLSystemUtil timeIsPast:expireTime]) {
                isSaccadeWrong = YES;
                NSLog(@"isSaccadeWrong = YES");
                return [[task stateSystem] stateNamed:@"PDSaccade"];
            }
            else {
                isSaccadeTooFast = YES;
                NSLog(@"isSaccadeTooFast = YES");
                return [[task stateSystem] stateNamed:@"PDSaccade"];
//                return [[task stateSystem] stateNamed:@"PDEndtrial"];
           }
        }
	}
    else if (keyCode != -1) {
        if ([LLSystemUtil timeIsPast:expireTime]) {
            eotCode = kEOTWrong;
        } else {
            eotCode = kEOTBroke;
        }
        return [[task stateSystem] stateNamed:@"PDEndtrial"];
    }
	if (![stimuli stimulusOn]) {
		return [[task stateSystem] stateNamed:@"PDPostTest"];;
	}
    return nil;
}


@end
