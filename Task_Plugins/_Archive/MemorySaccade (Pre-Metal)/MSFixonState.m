//
//  MSFixonState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MSFixonState.h"
#import "MSDigitalOut.h"
#import "MSUtilities.h"

@implementation MSFixonState

- (void)stateAction {

    [task.stimuli setFixSpotState:YES];
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:MSAcquireMSKey]];
    if ([[NSUserDefaults standardUserDefaults] boolForKey:MSDoSoundsKey]) {
        [[NSSound soundNamed:kFixOnSound] play];
    }
}

- (NSString *)name {

    return @"MSFixon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"MSEndtrial"];;
    }
    if (![[NSUserDefaults standardUserDefaults] boolForKey:MSFixateKey] && keyCode > -1) {
        return [task.stateSystem stateNamed:@"MSFixate"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:MSFixateKey] && [MSUtilities inWindow:fixWindow])  {
        return [task.stateSystem stateNamed:@"MSFixate"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"MSEndtrial"];;
    }
    else {
        return nil;
    }
}

@end
