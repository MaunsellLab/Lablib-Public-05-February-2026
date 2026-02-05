//
//  OKPUtilities.h
//  OKPower
//
//  Copyright 2013-2024 All rights reserved.
//

@interface OKPUtilities:NSObject {
    
}

+ (StimSetting *)getStimSetting;
+ (void)postFileEvents;
+ (void)requestReset;
+ (void)reset;
+ (BOOL)setArrayToCount;
+ (void)setArrayValues;
+ (void)updateBlockStatus;

@end

