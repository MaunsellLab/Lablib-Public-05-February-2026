//
// MTDUtilities.h
// MTND
//
// Copyright 2023-2026 All rights reserved.
//

#import "MTD.h"

@interface MTDUtilities : NSObject

+ (void)postFileEvents;
+ (BehaviorSetting *)getBehaviorSetting;
+ (MapSetting *)getMapSetting;
+ (StimSetting *)getStimSetting;
+ (void)initializeQuest;
+ (float)randUnitInterval:(long *)idum;
+ (void)requestReset;
+ (void)reset;
+ (float)spikeRateFromStimValue:(float)normalizedValue;
+ (NSString *)stringForStimDescEntry:(NSArray *)stimList entryIndex:(long)index trialDesc:(TrialDesc)trial;
+ (void)updateBlockStatus;

@end
