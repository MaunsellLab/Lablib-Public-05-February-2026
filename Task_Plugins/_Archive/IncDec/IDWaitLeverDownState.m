//
//  IDWaitLeverDownState
//  IncDec
//
//  Copyright 2016-2021 All rights reserved.
//

#import "IDWaitLeverDownState.h"
#import "IDUtilities.h"

@implementation IDWaitLeverDownState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitLeverDown"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kIDAcquireMSKey]];
}

- (NSString *)name;
{
    return @"IDWaitLeverDown";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    if (task.leverDown) {
        return [task.stateSystem stateNamed:@"IDLeverFixation"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    else {
        return nil;
    }
}

@end
