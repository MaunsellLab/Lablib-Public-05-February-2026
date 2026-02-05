//
// PRFUtilities.m
// PlaidRFMap
//
// Copyright 2013-2025 All rights reserved.
//
//

#import "PRFUtilities.h"
#import "PlaidRFMap.h"

#define kC50Squared 0.09
#define kDrivenRate 100.0
#define kSpontRate  5.0

@implementation PRFUtilities

// Version 1: Included version string, corrected error where voltages rather than powers were posted.
// Version 1.1: Added opto contrast setting to trialDesc
// Version 2.0: Fixed bug on RTs for in LLBehavMonitor

+ (void)postFileEvents;
{
    long lValue;
    float version = 2.0;
    char *idString = "PlaidRFMap Version 2.0";
    BlockStatus status;

    [PRFUtilities reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"version" withData:&version];
    status = task.blockStatus;
    [task.dataDoc putEvent:@"blockStatus" withData:&status];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kPRFStimDurationMSKey];
    [task.dataDoc putEvent:@"stimDurationMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kPRFPoststimMSKey];
    [task.dataDoc putEvent:@"poststimMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kPRFPrestimMSKey];
    [task.dataDoc putEvent:@"prestimMS" withData:&lValue];
}

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
{
    float oldValue = *pFloat;

    *pFloat = newValue;
    return (oldValue != *pFloat);
}

+ (void)loadContrastValues;
{
    long c0;
    float contrastValue;
    BlockStatus status = task.blockStatus;

    status.contrastValues[0] = 0.0;                       // first contrast is always zero
    for (c0 = status.contrasts - 1, contrastValue = status.maxContrast; c0 > 0; c0--) {
        status.contrastValues[c0] = contrastValue;
        contrastValue *= status.contrastFraction;
    }
    task.blockStatus = status;
}

+ (BOOL)longValueChanged:(long)newValue oldValue:(long *)pLong;
{
    long oldValue = *pLong;

    *pLong = newValue;
    return (oldValue != *pLong);
}

+ (BOOL)readBlockParameters;
{
    BOOL mustReset = NO;
    BlockStatus status = task.blockStatus;

    mustReset |= [self longValueChanged:[[NSUserDefaults standardUserDefaults] integerForKey:kPRFBlockLimitKey]
                               oldValue:&status.blockLimit];
    mustReset |= [self longValueChanged:[[NSUserDefaults standardUserDefaults] integerForKey:kPRFContrastsKey]
                               oldValue:&status.contrasts];
    mustReset |= [self floatValueChanged:[[NSUserDefaults standardUserDefaults] floatForKey:kPRFMaxContrastKey]
                                oldValue:&status.maxContrast];
    mustReset |= [self floatValueChanged:[[NSUserDefaults standardUserDefaults] floatForKey:kPRFContrastFactorKey]
                                oldValue:&status.contrastFraction];
    task.blockStatus = status;
    if (mustReset) {
        [self loadContrastValues];
        [PRFUtilities reset];
    }
    return mustReset;
}

+ (void)requestReset;
{
    if (task.mode == kTaskIdle) {
        [PRFUtilities reset];
    }
    else {
        task.resetFlag = YES;
    }
}

+ (void)reset;
{
    long c0, c1;
    long resetType = 0;
    BlockStatus status = task.blockStatus;

    for (c0 = 0; c0 < status.contrasts; c0++) {
        for (c1 = 0; c1 < status.contrasts; c1++) {
            status.contrastsDone[c0][c1] = 0;
        }
    }
    status.stimRemainingThisBlock = status.contrasts * status.contrasts;
    status.blocksDone = status.nextStimIndex = 0;
    status.leaderStimRemaining = ([[NSUserDefaults standardUserDefaults] boolForKey:kPRFDoLeaderKey]) ?
                                kNumLeaderStimuli : 0;
    task.blockStatus = status;
    task.trialCounter = 0;
    [task.dataDoc putEvent:@"reset" withData:&resetType];
    task.resetFlag = NO;
}

+ (void)setLeaderStimRemaining;
{
    BlockStatus status = task.blockStatus;

    status.leaderStimRemaining = ([[NSUserDefaults standardUserDefaults] boolForKey:kPRFDoLeaderKey]) ?
                                                        kNumLeaderStimuli : 0;
    task.blockStatus = status;
}
@end
