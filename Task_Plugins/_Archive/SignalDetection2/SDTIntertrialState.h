//
//  SDTIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTStateSystem.h"

@interface SDTIntertrialState : LLState {

	NSTimeInterval	expireTime;
}

- (BOOL)selectTrial;

@end
