//
//  SDSFixonState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "SDSFixonState.h"
//#import "SDSDigitalOut.h"
#import "SDSUtilities.h"

@implementation SDSFixonState

- (void)stateAction {

    [task.stimuli setFixSpot:YES];
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kSDSAcquireMSKey]];
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDSDoSoundsKey]) {
        [NSSound soundNamed:kFixOnSound].volume = 0.3; // settinf volume
        [[NSSound soundNamed:kFixOnSound] play];
    }
}

- (NSString *)name {

    return @"SDSFixon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if (![[NSUserDefaults standardUserDefaults] boolForKey:kSDSFixateKey] && keyCode > -1) {
        return [task.stateSystem stateNamed:@"SDSFixGrace"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDSFixateKey] && [SDSUtilities inWindow:fixWindow])  {
        return [task.stateSystem stateNamed:@"SDSFixGrace"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    else {
        return nil;
    }
}

@end
