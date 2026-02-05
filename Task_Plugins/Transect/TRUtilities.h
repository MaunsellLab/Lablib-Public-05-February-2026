//
// TRUtilities.h
// Transect
//
// Copyright 2013-2026 All rights reserved.
//

#import "TR.h"

@interface TRUtilities:NSObject {
    
}

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
+ (BOOL)longValueChanged:(long)newValue oldValue:(long *)pLong;
+ (void)postFileEvents;
+ (void)requestReset;
+ (void)reset;
+ (float)randUnitInterval:(long *)idum;

@end

