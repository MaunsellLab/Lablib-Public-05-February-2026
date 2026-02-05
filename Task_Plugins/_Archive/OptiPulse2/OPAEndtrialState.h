//
//  OPAEndtrialState.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "OPAStateSystem.h"

@interface OPAEndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
	NSTimeInterval      expireTime;
}

@property (assign) LLReward   reward;

@end
