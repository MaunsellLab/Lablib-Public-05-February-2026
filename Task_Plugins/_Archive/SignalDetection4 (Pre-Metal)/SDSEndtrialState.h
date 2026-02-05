//
//  SDSEndtrialState.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "SDSStateSystem.h"

@interface SDSEndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
	NSTimeInterval      expireTime;
    NSSpeechSynthesizer *synth;
}

- (void)bonusReward:(NSTimer *) timer;

@end
