//
//  IDIdleState.m
//  Experiment
//
//  Copyright (c) 2006-2021 All rights reserved.
//

#import "IDIdleState.h"

@implementation IDIdleState

- (void)stateAction;
{
    [task.dataController setDataEnabled:@NO];
    [task.dataController stopDevice];
//    [task.stimuli erase];
}

- (NSString *)name {

    return @"IDIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"IDStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"IDIntertrial"];
    }
    else {
        return nil;
    }
}

@end
