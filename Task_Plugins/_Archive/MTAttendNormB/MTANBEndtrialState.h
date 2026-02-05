//
//  MTANBEndtrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANBStateSystem.h"

@interface MTANBEndtrialState : LLState {

	NSTimeInterval	expireTime;
}

- (void)updateTrial:(BOOL)correct;

@end
