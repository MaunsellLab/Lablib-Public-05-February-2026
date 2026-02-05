//
// ASTUtilities.h
// AttendTuning
//
// Copyright 2013-2026. All rights reserved.
//

#include "AST.h"

@interface ASTUtilities:NSObject {
    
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

