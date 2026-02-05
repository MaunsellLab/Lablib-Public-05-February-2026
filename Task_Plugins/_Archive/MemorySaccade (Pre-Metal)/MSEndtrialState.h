//
//  MSEndtrialState.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MSStateSystem.h"

@interface MSEndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
	NSTimeInterval      expireTime;
    NSSpeechSynthesizer *synth;
    short           trialSpikesMS[10000];
}

- (void)bonusReward:(NSTimer *) timer;

@end
