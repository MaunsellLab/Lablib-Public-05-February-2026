//
//  SDEndtrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDStateSystem.h"

@interface SDEndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
	NSTimeInterval      expireTime;
    NSSpeechSynthesizer *synth;
}

- (void)bonusReward:(NSTimer *) timer;

@end
