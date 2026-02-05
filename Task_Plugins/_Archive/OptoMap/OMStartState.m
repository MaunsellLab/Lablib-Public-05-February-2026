//
//  OMStartState.m
//  OptoMap Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright 2003-2022. All rights reserved.
//

#import "OMStartState.h"

@implementation OMStartState

- (void)stateAction;
{
}

- (NSString *)name {

    return @"Start";
}

- (LLState *)nextState;
{
    return [task.stateSystem stateNamed:@"Idle"];
}

@end
