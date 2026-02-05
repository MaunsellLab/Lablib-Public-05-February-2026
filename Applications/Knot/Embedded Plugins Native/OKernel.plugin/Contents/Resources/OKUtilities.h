//
//  OKUtilities.h
//  OKernel
//
//  Copyright 2013-2024 All rights reserved.
//

@interface OKUtilities:NSObject {
    
}

+ (StimSetting *)getStimSetting;
+ (void)postFileEvents;
+ (void)requestReset;
+ (void)reset;
+ (BOOL)setArrayToCount:(StimType)stimType;
+ (void)setArrayValues:(StimType)stimType;
+ (void)updateBlockStatus;

@end

