//
//  CUIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CUStateSystem.h"

@interface CUIntertrialState : LLState {

	NSTimeInterval	expireTime;
}

- (BOOL)selectTrial;
- (void)selectReward:(long)targetOnTimeMS;

@end
