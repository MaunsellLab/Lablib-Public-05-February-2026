//
// MSUtilities.h
// MemorySaccade
//
// Copyright 2013-2024. All rights reserved.
//

#include "MS.h"

@interface MSUtilities:NSObject {
    
}

+ (void)postFileEvents;
+ (TaskSetting *)getTaskSetting;
+ (BOOL)inWindow:(LLEyeWindow *)window;
+ (void)requestReset;
+ (void)reset;
+ (float)randUnitInterval:(long *)idum;
+ (void)updateBlockStatus;

@end

