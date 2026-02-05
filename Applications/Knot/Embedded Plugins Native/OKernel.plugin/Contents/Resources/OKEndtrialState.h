//
//  OKEndtrialState.h
//
//  Copyright 2006-2024 All rights reserved.
//

#import "OKStateSystem.h"

@interface OKEndtrialState : LLState<NSSpeechSynthesizerDelegate>
{
 
}

@property (assign) LLReward   reward;

@end
