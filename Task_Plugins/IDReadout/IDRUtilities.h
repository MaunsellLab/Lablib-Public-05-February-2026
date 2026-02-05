//
// IDRUtilities.h
// IDReadout
//
// Copyright 2023-2026 All rights reserved.
//

#import "IDR.h"

@interface IDRUtilities : NSObject

+ (BehaviorSetting *)getBehaviorSetting;
+ (void)postFileEvents;
+ (void)requestReset;
+ (void)reset;
+ (void)resetBlockCounters;
+ (BOOL)updateBlockStatus;

@end
