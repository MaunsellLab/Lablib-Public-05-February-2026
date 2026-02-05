//
//  MTANIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANStateSystem.h"

@interface MTANIntertrialState : LLState {

	NSTimeInterval	expireTime;
}

- (BOOL)selectTrial;

@end
