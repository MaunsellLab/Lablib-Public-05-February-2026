//
//  MSIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MSStateSystem.h"

@interface MSIntertrialState : LLState {

    NSTimeInterval    expireTime;
}

@property (readonly) BOOL selectTrial;

@end
