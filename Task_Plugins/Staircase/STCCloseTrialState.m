//
// STCCloseTrialState.m
//
// Copyright 2018-2026 All rights reserved.
//

#import "STCCloseTrialState.h"
#import "STCUtilities.h"

@interface STCCloseTrialState()
@end

@implementation STCCloseTrialState

- (void)stateAction
{
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    if (resetFlag) {
        [STCUtilities reset];
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"STCCloseTrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"STCIdle"];
    }
    else {
        return [task.stateSystem stateNamed:@"STCIntertrial"];
    }
}

@end
