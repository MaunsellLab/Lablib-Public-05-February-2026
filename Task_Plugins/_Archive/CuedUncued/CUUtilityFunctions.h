//
//  CUUtilityFunctions.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#include "CU.h"

void			announceEvents(void);
BOOL            brokeFixation(LLEyeWindow *fixWindow, NSPoint fixStartDeg);
BehaviorSetting *getBehaviorSetting(void);
StimSetting		*getStimSetting(void);
void			requestReset(void);
void			reset(void);
BOOL			selectTrial(long *pIndex);
float			spikeRateFromStimValue(float normalizedValue);
float			randUnitInterval(long *idum);

@interface CUUtilityFunctions : NSObject {
    
}

+ (long)cueStateMapping:(long)cueState;
+ (BOOL)isCued:(long)cueState;
+ (void)loadBlockParameters;

@end

