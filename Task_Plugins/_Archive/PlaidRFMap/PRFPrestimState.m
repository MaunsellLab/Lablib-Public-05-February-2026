//
// PRFPrestimState.m
// PlaidRFMap
//
// Copyright 2006-2025 All rights reserved.
//

#import "PRFPrestimState.h"
#import "PRFStateSystem.h"

#define kL1     1.0
#define kL2     0.25
#define kSigma  0.25

@implementation PRFPrestimState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"preStimulus"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kPRFPrestimMSKey]];
}

- (NSString *)name;
{
    return @"PRFPrestim";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"PRFStimulate"];
    }
    return nil;
}

@end
