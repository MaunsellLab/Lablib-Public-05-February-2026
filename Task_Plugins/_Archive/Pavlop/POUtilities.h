//
// POUtilities.h
// Pavlop
//
// Copyright 2013-2025 All rights reserved.
//

#import "PO.h"

@interface POUtilities:NSObject {
    
}

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
+ (BOOL)longValueChanged:(long)newValue oldValue:(long *)pLong;
+ (void)postFileEvents;
+ (StimSetting *)getStimSetting;
+ (void)requestReset;
+ (void)reset;
+ (void)resetBlockStatus;
+ (float)randUnitInterval:(long *)idum;
+ (void)updateBlockStatus;

@end

