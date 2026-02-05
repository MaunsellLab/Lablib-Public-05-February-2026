//
//  UtilityFunctions.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#include "DCTUN.h"

void		announceEvents(void);
NSPoint		azimuthAndElevationForStimIndex(long index);
void		requestReset(void);
void		reset(void);
float		spikeRateFromStimValue(float normalizedValue);
void		updateGaborScaling(void);