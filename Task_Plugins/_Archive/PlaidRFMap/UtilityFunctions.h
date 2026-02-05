//
//  UtilityFunctions.h
//  PlaidRFMap
//
//  Copyright (c) 2006. All rights reserved.
//

void			announceEvents(void);
StimSetting		*getStimSetting(void);
void			requestReset(void);
void			reset(void);
BOOL			selectTrial(long *pIndex);
float			spikeRateFromStimValue(float normalizedValue);
float			randUnitInterval(long *idum);
void			updateBlockStatus(void);
