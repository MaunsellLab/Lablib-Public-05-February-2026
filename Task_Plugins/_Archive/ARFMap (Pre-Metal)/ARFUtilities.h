//
//  ARFUtilities.h
//  ARFMap
//
//  Created by John Maunsell on 7/2/12.
//  Copyright (c) 2012-2020 Harvard Medical School. All rights reserved.
//

#import "ARF.h"

@interface ARFUtilities : NSObject {
    
}


+ (void)postFileEvents;
+ (TaskSetting *)getTaskSetting;
+ (BOOL)inWindow:(LLEyeWindow *)window;
+ (void)requestReset;
+ (void)reset;
//+ (float)spikeRateFromStimValue:(float)normalizedValue;
+ (float)randUnitInterval:(long *)idum;
+ (void)updateBlockStatus;

@end
