//
//  VFIdleState.m
//  Experiment
//
//  Copyright 2006-2023 All rights reserved.
//

#import "VFIdleState.h"

@implementation VFIdleState

- (void)stateAction;
{
    [task.dataController setDataEnabled:@NO];
    [task.dataController stopDevice];
}

- (NSString *)name {

    return @"VFIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"VFStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"VFIntertrial"];
    }
    else {
        return nil;
    }
}

@end
