//
//  SDSFixGraceState.m
//  SignalDetection4
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDSFixGraceState.h"
#import "SDSUtilities.h"

@implementation SDSFixGraceState

- (void)stateAction;
{
    keyCode = -1;
    [task.dataDoc putEvent:@"fixGrace"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:SDSFixGraceMSKey]];
}

- (NSString *)name;
{
    return @"SDSFixGrace";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        if (![[NSUserDefaults standardUserDefaults] boolForKey:SDSFixateKey] || [SDSUtilities inWindow:fixWindow])  {
            return [task.stateSystem stateNamed:@"SDSFixate"];
        }
        else {
            eotCode = kEOTIgnored;
            return [task.stateSystem stateNamed:@"SDSEndtrial"];
        }
    }
    else {
        return nil;
    }
}

@end
