//
//  MTNIntertrialState.h
//  Experiment
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTNStateSystem.h"

@interface MTNIntertrialState : LLState {

    long argRand;
 
}

@property (readonly) BOOL selectTrial;

@end
