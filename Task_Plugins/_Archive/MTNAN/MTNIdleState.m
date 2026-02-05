//
//  MTNIdleState.m
//  Experiment
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTNIdleState.h"

@implementation MTNIdleState

- (void)stateAction;
{
    [task.dataController setDataEnabled:@NO];
    [task.dataController stopDevice];
    task.pBS->instructDone = 0;                    // do new instructions trials on restart
}

- (NSString *)name;
{
    return @"MTNIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"MTNStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"MTNIntertrial"];
    }
    else {
        return nil;
    }
}

@end
