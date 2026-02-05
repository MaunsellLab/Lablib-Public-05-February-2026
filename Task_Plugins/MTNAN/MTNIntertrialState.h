//
//  MTNIntertrialState.h
//  Experiment
//
//  Copyright 2006-2022 All rights reserved.
//

#import "MTNStateSystem.h"

@interface MTNIntertrialState : LLState {

    long argRand;
    NSTimeInterval    expireTime;
}

@property (readonly) BOOL selectTrial;

@end
