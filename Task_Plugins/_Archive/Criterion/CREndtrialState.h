//
//  CREndtrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CRStateSystem.h"

@interface CREndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
	NSTimeInterval      expireTime;
    NSSpeechSynthesizer *synth;
}

@end
