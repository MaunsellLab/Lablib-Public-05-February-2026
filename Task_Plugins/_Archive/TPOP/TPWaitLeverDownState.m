//
//  TPWaitLeverDownState
//  TPOP
//
//  Copyright 2016. All rights reserved.
//

#import "TPWaitLeverDownState.h"
#import "TPUtilities.h"

@implementation TPWaitLeverDownState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitLeverDown"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kTPAcquireMSKey]];
}

- (NSString *)name;
{
    return @"TPWaitLeverDown";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"TPEndtrial"];;
    }
    if (task.leverDown) {
        return [task.stateSystem stateNamed:@"TPLeverDown"];
    }
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"TPEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"TPEndtrial"];
    }
    else {
        return nil;
    }
}

@end
