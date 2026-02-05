//
//  OPAIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "OPAStateSystem.h"

@interface OPAIntertrialState : LLState {

    NSTimeInterval    expireTime;
}

@property (readonly) BOOL selectTrial;

@end
