//
//  SDSIntertrialState.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "SDSStateSystem.h"

@interface SDSIntertrialState : LLState {

    NSTimeInterval    expireTime;
}

- (long)activeOriIndex:(BlockStatus *)pBS validSide:(BOOL)validSide;
@property (readonly) BOOL selectTrial;

@end
