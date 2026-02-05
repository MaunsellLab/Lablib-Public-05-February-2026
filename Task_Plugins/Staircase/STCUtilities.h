//
// STCUtilities.h
// Staircase
//
// Copyright 2013-2026 All rights reserved.
//

#import "STC.h"

@interface STCUtilities:NSObject {
    
}

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
+ (void)initializeQuest;
+ (BOOL)longValueChanged:(long)newValue oldValue:(long *)pLong;
+ (void)postFileEvents;
+ (void)requestReset;
+ (void)reset;
+ (void)updateBlockStatus;

@end

