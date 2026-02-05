//
// ASTSaccadeState.m
// AttendTuning
//
// Copyright 2006-2026. All rights reserved.
//

#import "ASTSaccadeState.h"
#import "ASTUtilities.h"

@implementation ASTSaccadeState

- (void)stateAction {

    [task.dataDoc putEvent:@"saccade"];
    [task.digitalOut outputEventName:@"saccade" withData:0];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:ASTSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"ASTSaccade";
}

- (LLState *)nextState;
{    
    if ([LLSystemUtil timeIsPast:expireTime]) {
        //return [task.stateSystem stateNamed:@"ASTEndtrial"];
        return [task.stateSystem stateNamed:@"ASTPostSaccade"];
    }
    return nil;
}

@end
