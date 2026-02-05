//
// RFMapUtilityFunctions.h
//
// Copyright 2004-2026 All rights reserved.
//

#import <Lablib/LLStimTrainDevice.h>

#import "RF.h"

void			putParameterEvents(void);
void			requestReset(void);
void			reset(void);
BOOL			selectTrial(long *pIndex);
StimTrainData   *stimTrainParameters(double amplitudeUA);
double			spikeRateFromStimValue(double normalizedValue);
double			valueFromIndex(long index, StimParams *pStimParams);
