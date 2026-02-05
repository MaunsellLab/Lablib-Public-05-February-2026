//
// GARFUtilities.h
// GaborARFMap
//
// Copyright 2013-2026 All rights reserved.
//
//

#import "GARF.h"

@interface GARFUtilities : NSObject

+ (BehaviorSetting *)getBehaviorSetting;
+ (StimSetting *)getStimSetting;
+ (void)postFileEvents;
+ (float)randUnitInterval:(long *)idum;
+ (void)requestReset;
+ (void)reset;
+ (float)spikeRateFromStimValue:(float)normalizedValue;
+ (void)updateBlockStatus;
+ (void)updateCatchTrialPC;

@end
