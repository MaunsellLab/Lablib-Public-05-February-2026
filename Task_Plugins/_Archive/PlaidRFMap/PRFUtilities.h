//
// PRFUtilities.h
// PlaidRFMap
//
// Copyright 2013-2025 All rights reserved.
//
//

#import "PRF.h"

@interface PRFUtilities : NSObject

+ (void)loadContrastValues;
+ (void)postFileEvents;
+ (BOOL)readBlockParameters;
+ (void)requestReset;
+ (void)reset;
+ (void)setLeaderStimRemaining;

@end
