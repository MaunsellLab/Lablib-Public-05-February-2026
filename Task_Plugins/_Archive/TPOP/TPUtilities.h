//
//  TPUtilities.h
//  TPOP
//
//  Copyright (c) 2013-2020 All rights reserved.
//

#import "TP.h"

@interface TPUtilities:NSObject {
    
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

