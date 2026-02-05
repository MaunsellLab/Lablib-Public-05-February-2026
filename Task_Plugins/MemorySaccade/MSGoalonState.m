//
//  MSGoalonState.m
//
//  Copyright 2006-2024. All rights reserved.
//

#import "MSGoalonState.h"
//#import "MSDigitalOut.h"
#import "MSUtilities.h"

@implementation MSGoalonState

- (void)stateAction {
    
    expireTime = [LLSystemUtil timeFromNow:msTask.pT->goalDurMS];
//    [msTask.stimuli setGoalSpot:YES];
}

- (NSString *)name {

    return @"MSGoalon";
}

- (LLState *)nextState {

    if (msTask.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [msTask.stateSystem stateNamed:@"MSEndtrial"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kMSFixateKey] && ![msTask.behaveMonitor inWindow]) {
        eotCode = kEOTBroke;
        isSaccadeEarly = YES;
        return [msTask.stateSystem stateNamed:@"MSSaccade"];
    }
    else if (msTask.keyCode != -1) {
        eotCode = kEOTBroke;
        incompleteCode = kBreak;
        return [msTask.stateSystem stateNamed:@"MSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [msTask.stateSystem stateNamed:@"MSDelay"];
    }
    else {
        return nil;
    }
}

@end
