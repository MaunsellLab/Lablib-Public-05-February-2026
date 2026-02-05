//
// DRFStimulate.m
// DotsRFMap
//
// Copyright 2006-2026 All rights reserved.
//

#import "DRFStimulate.h" 
#import "DRFUtilities.h"

@implementation DRFStimulate

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    [task.stimuli startStimSequence];
}

- (NSString *)name;
{
    return @"DRFStimulate";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone || !task.stimuli.stimActive) {
        return [task.stateSystem stateNamed:@"DRFEndtrial"];
    }
    return nil;
}

@end
