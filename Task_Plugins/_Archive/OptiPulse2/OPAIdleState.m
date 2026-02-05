//
//  OPAIdleState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "OPAIdleState.h"

@implementation OPAIdleState

- (void)stateAction;
{
    [task.dataController setDataEnabled:@NO];
    [task.dataController stopDevice];
    [task.stimuli backgroundDim];

//    [task.matlabController saveFigureAsPDF];
}

- (NSString *)name {

    return @"OPAIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"OPAStop"];
    }
    if (task.mode != kTaskIdle) {
        return [task.stateSystem stateNamed:@"OPAIntertrial"];
    }
    else {
        return nil;
    }
}

@end
