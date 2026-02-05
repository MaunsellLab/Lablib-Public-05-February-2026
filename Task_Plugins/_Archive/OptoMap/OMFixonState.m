//
//  OMFixonState.m
//  OptoMap Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright 2003-2022. All rights reserved.
//

#import "OMFixonState.h"
#import "OMUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation OMFixonState

- (void)stateAction;
{
    [task.stimuli drawFixSpot];
    [task.dataDoc putEvent:@"fixOn"];
    [task.synthDataDevice doLeverDown];
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
    [task playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"Fixon";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    if (task.behaveMonitor.doFreeRun) {
        return [task.stateSystem stateNamed:@"Fixate"];
    }
    else if ([OMUtilities inWindow:fixWindow])  {
        return [task.stateSystem stateNamed:@"Fixate"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    else {
        return nil;
    }
}

@end
