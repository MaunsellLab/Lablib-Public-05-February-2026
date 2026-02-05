//
//  OPIdleState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "OPIdleState.h"

@implementation OPIdleState

- (void)stateAction;
{
    [task.dataController setDataEnabled:@NO];
    [task.dataController stopDevice];
//    [task.matlabController saveFigureAsPDF];
}

- (NSString *)name {

    return @"OPIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"OPStop"];
    }
    if (task.mode != kTaskIdle) {
        return [task.stateSystem stateNamed:@"OPIntertrial"];
    }
    else {
        return nil;
    }
}

@end
