//
// DRFUtilities.h
// DotsRFMap
//
// Copyright 2013-2026 All rights reserved.
//
//

#import "DRF.h"

@interface DRFUtilities : NSObject

+ (BehaviorSetting *)getBehaviorSetting;
+ (void)postFileEvents;
+ (float)randUnitInterval:(long *)idum;
+ (void)requestReset;
+ (void)reset;
+ (float)spikeRateFromStimValue:(float)normalizedValue;
+ (void)updateBlockStatus;

@end
