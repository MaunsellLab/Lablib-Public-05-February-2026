//
//  CRUtilities.h
//  Criterion
//
//  Copyright (c) 2013. All rights reserved.
//

#include "CR.h"

@interface CRUtilities:NSObject {
    
}

+ (void)announceEvents;
+ (BehaviorSetting *)getBehaviorSetting;
+ (StimSetting *)getStimSetting;
+ (BOOL)inWindow:(LLEyeWindow *)window;
+ (long)maxTargetIndex;
+ (void)requestReset;
+ (void)reset;
+ (float)spikeRateFromStimValue:(float)normalizedValue;
+ (float)randUnitInterval:(long *)idum;
+ (void)updateBlockStatus;

@end

