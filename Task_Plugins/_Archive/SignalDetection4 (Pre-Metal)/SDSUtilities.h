//
//  SDSUtilities.h
//  SignalDetection4
//
//  Copyright (c) 2013-2020 All rights reserved.
//

#import "SDS.h"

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

