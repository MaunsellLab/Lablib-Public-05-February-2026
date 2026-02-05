//
//  MTFBehaviorController.h
//  MTFeature
//
//  Copyright (c) 2006. All rights reserved.
//

#include "MTF.h"

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored
#define kMaxRT				1000

@interface MTFBehaviorController : LLScrollZoomWindow {

	long			experimentType;
	NSView			*documentView;
    LLHistView		*hist[kMaxContrasts];
    LLViewScale		*histScaling;
    NSColor 		*highlightColor;
    long			histHighlightIndex;
    NSMutableArray	*labelArray;
    NSMutableArray	*labelArrayCont;	
	StimParams		lastStimParams;
	float			maxCoherencePC;
	float			maxDirChangeDeg;
    NSMutableArray	*performance[kEOTs];				// an array of LLBinomDist
    LLPlotView		*perfPlot;
    LLPlotView		*reactPlot;
    NSMutableArray	*reactTimes;						// an array of LLNormDist
    long			responseTimeMS;
    double			rtDist[kMaxContrasts][kMaxRT];
	StimParams		stimParams;
	long			targetOnTimeMS;
	LLPlotView		*thresholdPlot;
	NSMutableArray	*thresholds;
	long			saccadeOnTimeMS;;
	TrialDesc		trial;
    NSMutableArray	*xAxisLabelArray;
	long			xAxisTickSpacing;
}

- (void)makeLabels;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
- (void)updateLimit;

@end
