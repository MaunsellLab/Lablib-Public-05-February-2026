//
//  MTANEndtrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANStateSystem.h"

@interface MTANEndtrialState : LLState {

	NSTimeInterval	expireTime;
}

- (void)updateTrial:(BOOL)correct;

@end
