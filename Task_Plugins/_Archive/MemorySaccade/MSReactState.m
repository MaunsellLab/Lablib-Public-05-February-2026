//
//  MSReactState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MSReactState.h"
#import "MSDigitalOut.h"
#import "MSUtilities.h"

#define kAlpha        2.5
#define kBeta        2.0

@implementation MSReactState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"react"];
    [digitalOut outputEvent:kReactDigitOutCode withData:(kReactDigitOutCode+1)];
    long respMS = trial.reactMS - trial.tooFastMS;
    expireTime = [LLSystemUtil timeFromNow:respMS];
}

- (NSString *)name;
{
    return @"MSReact";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"MSEndtrial"];;
    }
    if (![[NSUserDefaults standardUserDefaults] boolForKey:MSFixateKey]) {        // using the keyboard
        if (keyCode > -1) {
            eotCode = kEOTCorrect;
            return [task.stateSystem stateNamed:@"MSEndtrial"];
        }
    }
    else {
        if (![MSUtilities inWindow:fixWindow]) {   // started a saccade
            return [task.stateSystem stateNamed:@"MSSaccade"];
        }
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTFailed;
        return [task.stateSystem stateNamed:@"MSEndtrial"];
    }
    return nil;
}

@end
