//
// GRFUtilities.h
// GaborRFMap
//
// Copyright 2013-2026 All rights reserved.
//
//

#import "GRF.h"

@interface GRFUtilities : NSObject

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
