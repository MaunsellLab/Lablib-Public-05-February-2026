//
//  SDSUtilities.h
//  SignalDetection4
//
//  Copyright 2013-2024. All rights reserved.
//

#include "SDS.h"

@interface SDSUtilities:NSObject {
    
}

+ (void)announceEvents;
+ (BehaviorSetting *)getBehaviorSetting;
+ (StimSetting *)getStimSetting;
+ (BOOL)inWindow:(LLEyeWindow *)window;
+ (PulseTrainData  *)opticalTrainParameters:(float)amplitudeMW;
+ (void)requestReset;
+ (void)reset;
+ (float)spikeRateFromStimValue:(float)normalizedValue;
+ (float)randUnitInterval:(long *)idum;
+ (void)updateBlockStatus;

@end

