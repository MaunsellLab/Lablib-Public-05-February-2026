//
//  SDSFixonState.m
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDSFixonState.h"
#import "SDSUtilities.h"

@implementation SDSFixonState

- (void)stateAction {

    [task.stimuli setFixSpotState:YES];
    [task.dataDoc putEvent:@"fixOn"];
    [stimTrainDevice outputDigitalEvent:kFixOnDigitOutCode withData:(kFixOnDigitOutCode+1)];
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:SDSAcquireMSKey]];
    if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSDoSoundsKey]) {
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
    if (![[NSUserDefaults standardUserDefaults] boolForKey:SDSFixateKey] && keyCode > -1) {
        return [task.stateSystem stateNamed:@"SDSFixGrace"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSFixateKey] && [SDSUtilities inWindow:fixWindow])  {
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
