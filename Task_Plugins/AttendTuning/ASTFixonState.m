//
// ASTFixonState.m
// AttendTuning
//
// Copyright 2006-2026. All rights reserved.
//

#import "ASTFixonState.h"
#import "ASTUtilities.h"

@implementation ASTFixonState

- (void)stateAction;
{
    [task.stimuli fixSpotOn];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:ASTAcquireMSKey]];
}

- (NSString *)name;
{
    return @"ASTFixon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"ASTEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"ASTEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"ASTFixate"];
    }
    else {
        return nil;
    }
}

@end
