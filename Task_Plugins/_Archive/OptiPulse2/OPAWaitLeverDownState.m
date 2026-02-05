//
//  OPAWaitLeverDownState
//  OptiPulse2
//
//  Copyright 2016. All rights reserved.
//

#import "OPAWaitLeverDownState.h"
#import "OPAUtilities.h"

@implementation OPAWaitLeverDownState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitLeverDown"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kOPAAcquireMSKey]];
}

- (NSString *)name;
{
    return @"OPAWaitLeverDown";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"OPAEndtrial"];;
    }
    if (task.leverDown) {
        return [task.stateSystem stateNamed:@"OPALeverDown"];
    }
    else if (task.keyCode != -1) {
        eotCode = kEOTWrong;
        return [task.stateSystem stateNamed:@"OPAEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"OPAEndtrial"];
    }
    else {
        return nil;
    }
}

@end
