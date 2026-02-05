//
//  OPIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "OPStateSystem.h"

@interface OPIntertrialState : LLState {

    NSTimeInterval    expireTime;
}

@property (readonly) BOOL selectTrial;

@end
