//
//  VFUtilities.h
//
//  Copyright 2006-2023 All rights reserved.
//

#import "VF.h"

@interface VFUtilities:NSObject {
    
}

+ (void)postFileEvents;
+ (BehaviorSetting *)getBehaviorSetting;
+ (void)requestReset;
+ (void)reset;
//+ (BOOL)selectTrial:(long *)pIndex;
+ (float)spikeRateFromStimValue:(float)normalizedValue;

@end

