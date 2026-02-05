//
// FTFixonState.m
// Fixate Task
//
// Copyright 2003-2026. All rights reserved.
//

#import "FTFixonState.h"
#import "FTUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation FTFixonState

- (void)stateAction;
{
    [task.stimuli drawFixSpot];
    [task.dataDoc putEvent:@"fixOn"];
    [task.synthDataDevice doLeverDown];
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
    [task playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"Fixon";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"Fixate"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    else {
        return nil;
    }
}

@end
