//
// IDPUtilities.h
// IDPsych
//
// Copyright 2013-2026 All rights reserved.
//

#import "IDP.h"

@interface IDPUtilities : NSObject

+ (BehaviorSetting *)getBehaviorSetting;
+ (void)postFileEvents;
+ (void)requestReset;
+ (void)reset;
+ (float)spikeRateFromStimValue:(float)normalizedValue;

@end
