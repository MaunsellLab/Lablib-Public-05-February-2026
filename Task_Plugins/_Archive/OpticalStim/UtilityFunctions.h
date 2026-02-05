//
//  UtilityFunctions.h
//  Experiment
//
//  Created by John Maunsell on Fri Apr 04 2003.
//  Copyright (c) 2003. All rights reserved.
//

#include "OS.h"

void			announceEvents(void);
PulseTrainData	*currentTrainParameters(float amplitude);
PulseTrainData  *opticalTrainParameters(float amplitude);
float			*getFrequencyHz(long stimType);
long			*getPulseWidthUS(long stimType);
StimParams		*getStimParams(long stimType);
void			requestReset(void);
void			reset(void);
BOOL			selectTrial(long *pIndex);
double			spikeRateFromStimValue(double normalizedValue);
double			valueFromIndex(long index, StimParams *pStimParams);
