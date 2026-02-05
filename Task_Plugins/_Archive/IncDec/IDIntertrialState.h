//
//  IDIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006-2021 All rights reserved.
//

#import "IDStateSystem.h"

@interface IDIntertrialState : LLState {

    NSTimeInterval  expireTime;
}

@property (readonly) BOOL selectTrial;

@end
