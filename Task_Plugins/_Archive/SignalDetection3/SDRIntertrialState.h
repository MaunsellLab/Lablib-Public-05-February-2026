//
//  SDRIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDRStateSystem.h"

@interface SDRIntertrialState : LLState {

	NSTimeInterval	expireTime;
}

- (long)activeOriIndex:(BlockStatus *)pBS validSide:(BOOL)validSide;
- (BOOL)selectTrial;

@end
