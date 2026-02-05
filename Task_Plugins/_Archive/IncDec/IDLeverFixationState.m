//
//  IDLeverFixationState
//  IncDec
//
//  Copyright 2016-2021 All rights reserved.
//

#import "IDLeverFixationState.h"
#import "IDUtilities.h"

@implementation IDLeverFixationState

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kIDLeverFixationMSKey]];
}

- (NSString *)name;
{
    return @"IDLeverFixation";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    if (!task.leverDown) {
        return [task.stateSystem stateNamed:@"IDWaitLeverDown"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"IDLeverDown"];
    }
    else {
        return nil;
    }
}

@end
