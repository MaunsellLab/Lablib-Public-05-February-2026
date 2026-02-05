//
// MSSaccadeState.m
// MemorySaccade
//
// Created by Monkey User on 9/23/24.
//

#import "MSSaccadeState.h"
#import "MSUtilities.h"

@implementation MSSaccadeState

- (void)stateAction {

    [msTask.dataDoc putEvent:@"saccade"];
    [msTask.digitalOut outputEventName:@"saccade" withData:0];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kMSSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"MSSaccade";
}

- (LLState *)nextState;
{
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [msTask.stateSystem stateNamed:@"MSEndtrial"];
    }
    return nil;
}

@end

