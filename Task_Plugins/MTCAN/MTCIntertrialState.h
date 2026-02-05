//
//  MTCIntertrialState.h
//  Experiment
//
//  Copyright 2006-2022 All rights reserved.
//

#import "MTCStateSystem.h"

@interface MTCIntertrialState : LLState {

    long argRand;
    NSTimeInterval    expireTime;
}

@property (readonly) BOOL selectTrial;

@end
