//
//  VFUtilities.m
//
//  Copyright 2006-2023. All rights reserved.
//

#import "VF.h"
#import "VFMap.h"
#import "VFUtilities.h"

#define kC50Squared 0.09
#define kDrivenRate 100.0
#define kSpontRate  5.0

@implementation VFUtilities

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting behaviorSetting;
    
    behaviorSetting.intertrialMS =  [[NSUserDefaults standardUserDefaults] integerForKey:kVFIntertrialMSKey];
    behaviorSetting.rewardSchedule = [[NSUserDefaults standardUserDefaults] integerForKey:kVFRewardScheduleKey];
    behaviorSetting.rewardMS = [[NSUserDefaults standardUserDefaults] integerForKey:kVFRewardMSKey];
    return &behaviorSetting;
}

// Version 1: Included version string, corrected error where voltages rather than powers were posted.
// Version 1.1: Added opto contrast setting to trialDesc
// Version 2.0: Fixed bug on RTs for in LLBehavMonitor

+ (void)postFileEvents;
{
    long lValue;
    MapSettings settings;
    float version = 2.0;
    char *idString = "VFMap Version 2.0";
    
    [self reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"version" withData:&version];
    [task.dataDoc putEvent:@"mappingBlockStatus" withData:&mappingBlockStatus];
    [task.dataDoc putEvent:@"behaviorSetting" withData:[self getBehaviorSetting]];
    [task.mapStimTable updateBlockParameters];
    settings = [task.mapStimTable mapSettings];
    [task.dataDoc putEvent:@"mapSettings" withData:&settings];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kVFMapStimDurationMSKey];
    [task.dataDoc putEvent:@"mapStimDurationMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kVFMapInterstimDurationMSKey];
    [task.dataDoc putEvent:@"mapInterstimDurationMS" withData:&lValue];
}

+ (void)requestReset;
{
    if (task.mode == kTaskIdle) {
        [self reset];
    }
    else {
        resetFlag = YES;
    }
}

+ (void)reset;
{
    long resetType = 0;
    
    [task.dataDoc putEvent:@"reset" withData:&resetType];
}

+ (float)spikeRateFromStimValue:(float)normalizedValue;
{
    double vSquared;
    
    vSquared = normalizedValue * normalizedValue;
    return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}

@end
