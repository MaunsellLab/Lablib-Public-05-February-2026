//
//  OPAUtilities.h
//  OptiPulse2
//
//  Copyright (c) 2013-2020 All rights reserved.
//

@interface OPAUtilities:NSObject {
    
}

+ (void)postFileEvents;
+ (StimSetting *)getStimSetting;
+ (void)requestReset;
+ (void)reset;
+ (BOOL)setArrayToCount:(StimType)stimType;
+ (void)setArrayValues:(StimType)stimType;
+ (void)updateBlockStatus;

@end

