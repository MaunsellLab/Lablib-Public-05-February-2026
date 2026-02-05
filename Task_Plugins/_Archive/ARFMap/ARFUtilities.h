//
// ARFUtilities.h
// ARFMap
//
// Copyright 2012 Harvard Medical School. All rights reserved.
//

#include "ARF.h"

@interface ARFUtilities : NSObject {
    
}

+ (void)postFileEvents;
+ (TaskSetting *)getTaskSetting;
+ (BOOL)inWindow:(LLEyeWindow *)window;
+ (void)requestReset;
+ (void)reset;
+ (PulseTrainData  *)opticalTrainParameters:(float)amplitudeMW;
+ (float)randUnitInterval:(long *)idum;
+ (void)updateBlockStatus;

@end
