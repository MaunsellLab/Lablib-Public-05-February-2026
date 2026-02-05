//
//  TPIdleState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "TPIdleState.h"

@implementation TPIdleState

- (void)stateAction;
{
    [task.dataController setDataEnabled:@NO];
    [task.dataController stopDevice];
}

- (NSString *)name {

    return @"TPIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"TPStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"TPIntertrial"];
    }
    else {
        return nil;
    }
}

@end
