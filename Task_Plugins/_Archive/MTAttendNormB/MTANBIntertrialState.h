//
//  MTANBIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANBStateSystem.h"

@interface MTANBIntertrialState : LLState {

	NSTimeInterval	expireTime;
}

- (BOOL)selectTrial;

@end
