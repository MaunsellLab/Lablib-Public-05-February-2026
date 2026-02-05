//
//  CRIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CRStateSystem.h"


@interface CRIntertrialState : LLState {

	NSTimeInterval	expireTime;
}

- (BOOL)selectTrial;

@end
