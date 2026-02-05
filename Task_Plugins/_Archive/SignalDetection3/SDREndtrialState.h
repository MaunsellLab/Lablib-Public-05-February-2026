//
//  SDREndtrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDRStateSystem.h"

@interface SDREndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
	NSTimeInterval      expireTime;
    NSSpeechSynthesizer *synth;
}

- (void)bonusReward:(NSTimer *) timer;

@end
