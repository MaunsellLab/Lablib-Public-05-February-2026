//
//  OMFixateState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright 2003-2022. All rights reserved.
//

#import "OMFixateState.h"
#import "OMUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation OMFixateState

- (void)stateAction {

    long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kOMFixateMSKey];
    long fixateJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kOMFixateJitterPCKey];
    
    if (!task.behaveMonitor.doFreeRun) {                // fixation required && fixated
        [task.dataDoc putEvent:@"fixate"];
        [task playSoundNamed:@"fixate"];
    }
    [task.dataDoc putEvent:@"fixate"];
    if (fixateJitterPC > 0) {
        fixateMS *= 1 + fixateJitterPC/100;
    }
    expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name {

    return @"Fixate";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    if (!task.behaveMonitor.doFreeRun && ![OMUtilities inWindow:fixWindow]) {
        eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTCorrect;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    return nil;
}

@end
