//
//  TPEndtrialState.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "TPStateSystem.h"

@interface TPEndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
	NSTimeInterval      expireTime;
}

@end
