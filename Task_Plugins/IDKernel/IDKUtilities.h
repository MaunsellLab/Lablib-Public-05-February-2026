//
// IDKUtilities.h
// IDKernel
//
// Copyright 2023-2026 All rights reserved.
//

#import "IDK.h"

@interface IDKUtilities : NSObject

+ (BehaviorSetting *)getBehaviorSetting;
+ (void)postFileEvents;
+ (void)requestReset;
+ (void)reset;
+ (void)resetBlockCounters;
+ (BOOL)updateBlockStatus;

@end
