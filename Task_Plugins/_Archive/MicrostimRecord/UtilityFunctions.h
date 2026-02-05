//
//  UtilityFunctions.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#include "MR.h"

void			announceEvents(void);
float			currentFromIndex(long index);
float			frequencyFromIndex(long pulseIndex);
BehaviorSetting *getBehaviorSetting(void);
StimSetting		*getStimSetting(void);
void			postBlockStatus(void);
void			requestReset(void);
void			reset(void);
BOOL			selectTrial(long *pIndex);
float			spikeRateFromStimValue(float normalizedValue);
float			randUnitInterval(long *idum);
StimTrainData	*stimTrainParameters(void);
