//
//  TPIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "TPStateSystem.h"

@interface TPIntertrialState : LLState {

    NSTimeInterval    expireTime;
}

- (BOOL)selectTrial;

@end
