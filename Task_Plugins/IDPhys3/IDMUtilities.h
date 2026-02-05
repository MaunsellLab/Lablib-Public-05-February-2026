//
// IDMUtilities.h
// IDPhys3
//
// Copyright 2023-2026 All rights reserved.
//

#import "IDM.h"

@interface IDMUtilities : NSObject

+ (BehaviorSetting *)getBehaviorSetting;
+ (void)postFileEvents;
+ (float)randUnitInterval:(long *)idum;
+ (void)requestReset;
+ (void)reset;
+ (void)resetBlockCounters;
+ (void)updateBlockStatus;
//+ (void)updateDoneCounters;

@end
