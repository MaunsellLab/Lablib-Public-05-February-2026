//
//  TPReactState.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "TPStateSystem.h"

@interface TPWaitResponseState : LLState {

	NSTimeInterval expireTime;
}

@end
