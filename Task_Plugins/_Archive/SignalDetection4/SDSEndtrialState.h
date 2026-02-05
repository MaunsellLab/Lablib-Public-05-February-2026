//
//  SDSEndtrialState.h
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDSStateSystem.h"

@interface SDSEndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
 
    NSSpeechSynthesizer *synth;
}

- (void)bonusReward:(NSTimer *) timer;

@end
