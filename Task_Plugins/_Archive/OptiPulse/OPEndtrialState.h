//
//  OPEndtrialState.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "OPStateSystem.h"

@interface OPEndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
	NSTimeInterval      expireTime;
}

@property (assign) LLReward   reward;

@end
