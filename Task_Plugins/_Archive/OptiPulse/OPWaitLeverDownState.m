//
//  OPWaitLeverDownState
//  OptiPulse
//
//  Copyright 2016. All rights reserved.
//

#import "OPWaitLeverDownState.h"
#import "OPUtilities.h"

@implementation OPWaitLeverDownState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitLeverDown"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kOPAcquireMSKey]];
}

- (NSString *)name;
{
    return @"OPWaitLeverDown";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"OPEndtrial"];;
    }
    if (task.leverDown) {
        return [task.stateSystem stateNamed:@"OPLeverDown"];
    }
    else if (task.keyCode != -1) {
        eotCode = kEOTWrong;
        return [task.stateSystem stateNamed:@"OPEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"OPEndtrial"];
    }
    else {
        return nil;
    }
}

@end
