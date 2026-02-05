//
//  UtilityFunctions.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#include "MTANB.h"

void			announceEvents(void);
NSPoint			azimuthAndElevationForStimIndex(long index);
float			contrastFromIndex(long index, long state);
long			getContrastsPerState(long state);
StimParams		*getStimParams(void);
void			putBlockDataEvents(long blocksDone);
void			requestReset(void);
void			reset(void);
BOOL			selectTrial(long *pIndex);
float			spikeRateFromStimDesc(StimDesc *pSD);
float			spikeRateFromStimValue(float normalizedValue);
long			stimPerBlock(void);
long			stimDoneThisBlock(long blocksDone);
long			repsDoneForState(long state);
void			updateBlockStatus(void);
float			valueFromIndex(long index, StimParams *pStimParams, long state);
