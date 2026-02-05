//
//  DCIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DCStateSystem.h"

@interface DCIntertrialState : LLState {

	NSTimeInterval	expireTime;
}

- (BOOL)selectTrial;

@end
