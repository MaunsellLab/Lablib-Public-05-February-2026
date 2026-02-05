//
//  OKPEndtrialState.h
//
//  Copyright 2006-2024 All rights reserved.
//

#import "OKPStateSystem.h"

@interface OKPEndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
 
}

@property (assign) LLReward   reward;

@end
