//
// OMUtilities.h
// OptoMap
//
// Copyright 2013-2025 All rights reserved.
//

#import "OM.h"

@interface OMUtilities:NSObject {
    
}

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
+ (BOOL)longValueChanged:(long)newValue oldValue:(long *)pLong;
+ (void)postFileEvents;
+ (void)requestReset;
+ (void)reset;
+ (float)randUnitInterval:(long *)idum;

@end

