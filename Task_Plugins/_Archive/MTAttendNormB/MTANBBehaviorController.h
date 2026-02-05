//
//  MTANBBehaviorController.h
//  MTAttendNormB
//
//  Copyright (c) 2009. All rights reserved.
//

#include "MTANB.h"

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored
#define kMaxRT				1000

@interface MTANBBehaviorController : LLScrollZoomWindow {

	BOOL			firstInTrial;
	long			points;
	NSColor			*stateColors[kNumStates];
	long			targetTime;
	LLPlotView		*thresholdPlot;
	NSMutableArray	*thresholds[kNumStates];
	TrialDesc		trial;
}

@end
