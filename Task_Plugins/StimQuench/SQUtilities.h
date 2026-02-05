//
// SQUtilities.h
// StimQuench
//
// Copyright 2013-2026 All rights reserved.
//

#import "SQ.h"

@interface SQUtilities:NSObject {
    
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

