//
//  MSTooFastState.m
//
//  Copyright 2006-2024. All rights reserved.
//

#import "MSTooFastState.h"
#import "MSUtilities.h"

@implementation MSTooFastState

- (void)stateAction;
{
    [msTask.dataDoc putEvent:@"tooFast"];
    expireTime = [LLSystemUtil timeFromNow:msTask.pT->tooFastMS];
}

- (NSString *)name {

    return @"MSTooFast";
}

- (LLState *)nextState {

    if (msTask.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [msTask.stateSystem stateNamed:@"MSEndtrial"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kMSFixateKey]) {
        if (![MSUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            isSaccadeTooFast = YES;
            return [msTask.stateSystem stateNamed:@"MSSaccade"];
        }
    }
    else if (msTask.keyCode != -1) {
        eotCode = kEOTBroke;
        incompleteCode = kTooFast;
        return [msTask.stateSystem stateNamed:@"MSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [msTask.stateSystem stateNamed:@"MSReact"];
    }
    return nil;
}

@end
