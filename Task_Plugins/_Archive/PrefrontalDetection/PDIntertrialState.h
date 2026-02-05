//
//  PDIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDStateSystem.h"

@interface PDIntertrialState : LLState {

	NSTimeInterval	expireTime;
}

- (BOOL)selectTrial;

@end
