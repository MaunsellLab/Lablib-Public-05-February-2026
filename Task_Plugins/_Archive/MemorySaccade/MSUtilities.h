//
//  MSUtilities.h
//  MemorySaccade
//
//  Copyright (c) 2013-2020 All rights reserved.
//

#import "MS.h"

@interface MSUtilities:NSObject {
    
}

+ (void)postFileEvents;
+ (TaskSetting *)getTaskSetting;
+ (BOOL)inWindow:(LLEyeWindow *)window;
+ (void)requestReset;
+ (void)reset;
+ (float)spikeRateFromStimValue:(float)normalizedValue;
+ (float)randUnitInterval:(long *)idum;
+ (void)updateBlockStatus;

@end

