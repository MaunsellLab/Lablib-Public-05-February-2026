//
//  MTCIntertrialState.h
//  Experiment
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTCStateSystem.h"

@interface MTCIntertrialState : LLState {

    long argRand;
 
}

@property (readonly) BOOL selectTrial;

@end
