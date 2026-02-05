//
//  UtilityFunctions.h
//  Experiment
//
//  Created by John Maunsell on Fri Apr 04 2003.
//  Copyright (c) 2003. All rights reserved.
//

#include "HA.h"

/*ChannelDesc		*getChannel1Desc(void);
ChannelDesc		*getChannel2Desc(void);
ChannelDesc		*getChannel3Desc(void);
ChannelDesc		*getChannel4Desc(void);
ChannelDesc		*getChannel5Desc(void);
ChannelDesc		*getChannel6Desc(void);
ChannelDesc		*getChannel7Desc(void);
ChannelDesc		*getChannel8Desc(void);*/
StimParams		*getStimParams(void);
ImageParams		*getImageParams (void);
void			announceEvents(void);
void			requestReset(void);
void			reset(void);
BOOL			selectTrial(long *pIndex);
double			spikeRateFromStimValue(double normalizedValue);
NSPoint			valueFromIndex(short aziIndex, short sizeIndex, StimParams *pImageParams);
