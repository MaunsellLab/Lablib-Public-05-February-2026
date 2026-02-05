//
//  UtilityFunctions.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#include "OC.h"

void			announceEvents(void);
BOOL            brokeFixation(LLEyeWindow *fixWindow, NSPoint fixStartDeg);
BehaviorSetting *getBehaviorSetting(void);
StimSetting		*getStimSetting(void);
void			requestReset(void);
void			reset(void);
BOOL			selectTrial(long *pIndex);
float			spikeRateFromStimValue(float normalizedValue);
float			randUnitInterval(long *idum);
void			loadBlockParameters(void);
