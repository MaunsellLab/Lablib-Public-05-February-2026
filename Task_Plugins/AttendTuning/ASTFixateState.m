//
// ASTFixateState.m
// AttendTuning
//
// Copyright 2006-2026. All rights reserved.
//

#import "ASTFixateState.h"
#import "ASTUtilities.h"

@implementation ASTFixateState

- (void)stateAction;
{
    long fixateMS = [task.defaults integerForKey:kASTFixateMSKey];
    long fixJitterPC = [task.defaults integerForKey:kASTFixJitterPCKey];
        
    [NSSound soundNamed:@"fixate"].volume = 0.3;
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kASTPlaySoundsKey]) {
        [task playSoundNamed:@"fixate"];
    }
    if (fixJitterPC > 0){
        long fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
        fixateMS += rand() % (fixJitterMS + 1);
    }
    if (![task.defaults boolForKey:kASTDoFreeRunKey]) {   // fixation required && fixated
        [task.digitalOut outputEventName:@"fixate" withData:fixateMS];
        [task.dataDoc putEvent:@"fixate"];
    }
    expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name;
{
    return @"ASTFixate";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"ASTEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"ASTEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"ASTStartStim"];
    }
    return nil;
}

@end
