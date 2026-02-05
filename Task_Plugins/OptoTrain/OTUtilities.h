//
// OTUtilities.h
// OptoTrain
//
// Copyright 2013-2026 All rights reserved.
//

#import "OT.h"

@interface OTUtilities:NSObject {
    
}

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
+ (BOOL)longValueChanged:(long)newValue oldValue:(long *)pLong;
+ (void)postFileEvents;
+ (StimSetting *)getStimSetting;
+ (void)requestReset;
+ (void)reset;
+ (void)resetBlockStatus;
+ (void)updateBlockStatus;

@end

