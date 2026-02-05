//
//  MSFixoffState.m
//  MemorySaccade
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MSFixoffState.h"
#import "MSDigitalOut.h"
#import "MSUtilities.h"

@implementation MSFixoffState

- (void)stateAction {

    [task.stimuli setFixSpotState:NO];
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(blockStatus.azimuthDeg[trial.positionIndex],
                                                     blockStatus.elevationDeg[trial.positionIndex])];
}

- (NSString *)name;
{
    return @"MSFixoff";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"MSEndtrial"];;
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:MSFixateKey] && ![MSUtilities inWindow:fixWindow]) {
        eotCode = kEOTBroke;
        isSaccadeEarly = YES;
        return [task.stateSystem stateNamed:@"MSSaccade"];
    }
    else {
        return [task.stateSystem stateNamed:@"MSTooFast"];
    }
}

@end
