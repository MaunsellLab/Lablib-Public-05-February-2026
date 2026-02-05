//
//  SDTEndtrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTStateSystem.h"

@interface SDTEndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
	NSTimeInterval      expireTime;
    NSSpeechSynthesizer *synth;
}

- (void)bonusReward:(NSTimer *) timer;

@end
