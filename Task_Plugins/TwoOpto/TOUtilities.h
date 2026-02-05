//
// TOUtilities.h
// TwoOpto
//
// Copyright 2013-2026 All rights reserved.
//

#import "TO.h"

@interface TOUtilities:NSObject {
    
}

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
+ (BOOL)longValueChanged:(long)newValue oldValue:(long *)pLong;
+ (void)postFileEvents;
+ (void)requestReset;
+ (void)reset;
+ (float)randUnitInterval:(long *)idum;

@end

