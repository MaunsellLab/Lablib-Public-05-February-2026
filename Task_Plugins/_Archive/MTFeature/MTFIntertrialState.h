//
//  MTFIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTFStateSystem.h"

@interface MTFIntertrialState : LLState {

	NSTimeInterval	expireTime;
}

- (BOOL)selectTrial;

@end
