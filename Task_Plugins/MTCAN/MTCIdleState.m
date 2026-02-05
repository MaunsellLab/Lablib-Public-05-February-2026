//
//  MTCIdleState.m
//  Experiment
//
//  Copyright 2006-2022 All rights reserved.
//

#import "MTCIdleState.h"

@implementation MTCIdleState

- (void)stateAction;
{
    [task.dataController setDataEnabled:@NO];
    [task.dataController stopDevice];
    task.pBS->instructDone = 0;                    // do new instructions trials on restart
}

- (NSString *)name;
{
    return @"MTCIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"MTCStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"MTCIntertrial"];
    }
    else {
        return nil;
    }
}

@end
