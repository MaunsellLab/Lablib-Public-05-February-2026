//
//  IDReactState.h
//  Experiment
//
//  Copyright (c) 2006-2021 All rights reserved.
//

#import "IDStateSystem.h"

@interface IDWaitResponseState : LLState {

	NSTimeInterval expireTime;
}

@end
