//
//  MTANBehaviorController.h
//  MTAttendNorm
//
//  Copyright (c) 2009. All rights reserved.
//

#include "MTAN.h"

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored
#define kMaxRT				1000

@interface MTANBehaviorController : LLScrollZoomWindow {

	long			points;
	NSColor			*stateColors[kAttendStates];
	LLPlotView		*thresholdPlot;
	NSMutableArray	*thresholds[kAttendStates];
	TrialDesc		trial;
}

@end
