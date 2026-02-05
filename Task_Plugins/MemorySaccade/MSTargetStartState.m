//
//  MSTargetStart.m
//  MemorySaccade
//
//  Created by Monkey User on 10/22/24.
//

#import "MSTargetStartState.h"
#import "MSUtilities.h"

@implementation MSTargetStartState

- (void)stateAction;
{
    [msTask.stimuli startTargetSequence];
}

- (NSString *)name;
{
    return @"MSTargetStart";
}

- (LLState *)nextState;
{
    if (msTask.mode == kTaskIdle) {
        return [msTask.stateSystem stateNamed:@"MSEndtrial"];
    }
    if (msTask.behaveMonitor.state == kBehaveStateDone) {
        if (msTask.behaveMonitor.eotCode == kEOTFailed || msTask.behaveMonitor.monitoredBehavior != kEye) {
            return [msTask.stateSystem stateNamed:@"MSEndtrial"];
        }
        else {
            return [msTask.stateSystem stateNamed:@"MSSaccade"];         // saccade during the response period
        }
    }
    return nil;
}

@end

