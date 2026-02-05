//
//  IDUtilities.h
//  IncDec
//
//  Copyright (c) 2013-2021 All rights reserved.
//

#import "ID.h"

@interface IDUtilities:NSObject {
    
}

+ (void)checkRepCount;
+ (void)postFileEvents;
+ (StimSetting *)getStimSetting;
+ (void)requestReset;
+ (void)reset;
+ (float)randUnitInterval:(long *)idum;
+ (BOOL)setArrayToCount;
+ (void)setArrayValues;
+ (void)updateBlockStatus;

@end

