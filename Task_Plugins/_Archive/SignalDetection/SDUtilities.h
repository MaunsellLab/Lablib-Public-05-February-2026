//
//  SDUtilities.h
//  SignalDetection
//
//  Copyright (c) 2013. All rights reserved.
//

#include "SD.h"

@interface SDUtilities:NSObject {
    
}

+ (void)announceEvents;
+ (BehaviorSetting *)getBehaviorSetting;
+ (StimSetting *)getStimSetting;
+ (BOOL)inWindow:(LLEyeWindow *)window;
+ (void)requestReset;
+ (void)reset;
+ (float)spikeRateFromStimValue:(float)normalizedValue;
+ (float)randUnitInterval:(long *)idum;
+ (void)updateBlockStatus;

@end

