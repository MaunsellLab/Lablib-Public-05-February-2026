//
//  UtilityFunctions.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#include "DC.h"

void			announceEvents(void);
NSPoint			azimuthAndElevationForStim(void);
//NSPoint			azimuthAndElevationForStimIndex(long index);
NSPoint			azimuthAndElevationForSurround(long index);
BlockStatus		*getBlockStatus(void);
BehaviorSetting *getBehaviorSetting(void);
StimSetting		*getStimSetting(void);
//void			putBlockDataEvents(long blocksDone);
void			requestReset(void);
void			reset(void);
BOOL			selectTrial(long *pIndex);
float			spikeRateFromStimValue(float normalizedValue);
//long			stimPerBlock(void);
//long			stimDoneThisBlock(long blocksDone);
//long			repsDoneAtLoc(long loc);
void			updateBlockStatus(void);
void			updateCatchTrialPC(void);
void			updateGaborScaling(void);
float			randUnitInterval(long *idum);