//
//  MSIdleState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MSIdleState.h"

@implementation MSIdleState

- (void)stateAction;
{
    [task.dataController setDataEnabled:@NO];
    [task.dataController stopDevice];                                     // *** New from Bram's code V4CAN
}
- (NSString *)name {

    return @"MSIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"MSStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        NSLog(@"Idle: task mode %ld, going to intertrial", task.mode);
        return [task.stateSystem stateNamed:@"MSIntertrial"];
    }
    else {
        return nil;
    }
}

@end
