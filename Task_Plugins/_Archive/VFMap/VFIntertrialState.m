//
//  VFIntertrialState.m
//  Experiment
//
//  Copyright 2006-2023 All rights reserved.
//

#import "VFIntertrialState.h"
#import "VFUtilities.h"
#import <Lablib/LLSystemUtil.h>


@implementation VFIntertrialState

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kVFIntertrialMSKey]];
    eotCode = kEOTCorrect;                // default eot code is correct
    mappingBlockStatus.blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kVFMappingBlocksKey];
    [task.dataDoc putEvent:@"mappingBlockStatus" withData:(void *)&mappingBlockStatus];
    if (mappingBlockStatus.blocksDone >= mappingBlockStatus.blockLimit) {
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    [task.stimuli makeStimList];
    [task.dataController startDevice];
}

- (NSString *)name {

    return @"VFIntertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"VFIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"VFStimulate"];
    }
    return nil;
}

@end
