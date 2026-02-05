//
//  IDEndtrialState.h
//  Experiment
//
//  Copyright (c) 2006-2021 All rights reserved.
//

#import "IDStateSystem.h"

@interface IDEndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
	NSTimeInterval      expireTime;
}

@end
