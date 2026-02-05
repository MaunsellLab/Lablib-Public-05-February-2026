//
//  SDIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDStateSystem.h"

@interface SDIntertrialState : LLState {

	NSTimeInterval	expireTime;
}

- (BOOL)selectTrial;

@end
