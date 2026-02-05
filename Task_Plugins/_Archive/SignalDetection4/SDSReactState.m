//
//  SDSReactState.m
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDSReactState.h"
#import "SDSUtilities.h"

#define kAlpha        2.5
#define kBeta        2.0

@implementation SDSReactState

- (void)stateAction;
{
   
    [task.dataDoc putEvent:@"react"];
    [stimTrainDevice outputDigitalEvent:kReactDigitOutCode withData:(kReactDigitOutCode+1)];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kSDSRespTimeMSKey] -
                    [[NSUserDefaults standardUserDefaults] integerForKey:SDSTooFastMSKey]];

    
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
    if (![[NSUserDefaults standardUserDefaults] boolForKey:SDSFixateKey]) {       // using the keyboard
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
