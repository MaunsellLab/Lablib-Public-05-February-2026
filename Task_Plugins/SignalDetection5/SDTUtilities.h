//
// SDTUtilities.h
// SignalDetection5
//
// Copyright 2013-2026. All rights reserved.
//

#include "SDT.h"

@interface SDTUtilities:NSObject {
    
}

+ (void)postFileEvents;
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

