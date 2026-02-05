//
//  PDEndtrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDStateSystem.h"

@interface PDEndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
	NSTimeInterval      expireTime;
    NSSpeechSynthesizer *synth;
}

- (void)bonusReward:(NSTimer *) timer;

@end
