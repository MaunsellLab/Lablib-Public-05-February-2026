//
//  SDSReactState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "SDSReactState.h"
#import "SDSUtilities.h"
//#import "SDSDigitalOut.h"

#define kAlpha        2.5
#define kBeta        2.0

@implementation SDSReactState

- (void)stateAction;
{
   
    [task.dataDoc putEvent:@"react"];
//    [digitalOut outputEvent:kReactDigitOutCode withData:(kReactDigitOutCode+1)];
    [stimTrainDevice outputDigitalEvent:kReactDigitOutCode withData:(kReactDigitOutCode+1)];

    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kSDSRespTimeMSKey] -
                    [[NSUserDefaults standardUserDefaults] integerForKey:kSDSTooFastMSKey]];

    
}

- (NSString *)name;
{
    return @"SDSReact";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if (![[NSUserDefaults standardUserDefaults] boolForKey:kSDSFixateKey]) {       // using the keyboard
        if (keyCode > -1) {                                 // key hit
            eotCode = kEOTCorrect;
            return [task.stateSystem stateNamed:@"SDSEndtrial"];
        }
    }
    else {
        if (![SDSUtilities inWindow:fixWindow]) {           // started a saccade
            return [task.stateSystem stateNamed:@"SDSSaccade"];
        }
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    return nil;
}

@end
