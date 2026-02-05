//
// MTSUtilities.h
// MTSigma
//
// Copyright 2023-2026 All rights reserved.
//

#import "MTS.h"

@interface MTSUtilities : NSObject

+ (void)postFileEvents;
//+ (BehaviorSetting *)getBehaviorSetting;
//+ (MapSetting *)getMapSetting;
//+ (StimSetting *)getStimSetting;
+ (void)initializeQuest;
+ (float)randUnitInterval:(long *)idum;
+ (void)requestReset;
+ (void)reset;
+ (NSString *)stringForStimDescEntry:(NSArray *)stimList entryIndex:(long)index trialDesc:(TrialDesc)trial;
+ (void)updateBlockStatus;

@end
