//
//  DCBehaviorController.h
//  DirectionChange
//
//  Copyright (c) 2006. All rights reserved.
//

#include "DC.h"

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored
#define kMaxRT				1000

@interface DCBehaviorController : LLScrollZoomWindow {

	BlockStatus		blockStatus;
	NSView			*documentView;
    LLHistView		*hist[kMaxDirChanges];
    LLViewScale		*histScaling;
    NSColor 		*highlightColor;
    long			histHighlightIndex;
    NSMutableArray	*labelArray;
	BlockStatus		lastBlockStatus;
	long			lastMaxTargetTimeMS;
	long			lastMinTargetTimeMS;
	long			maxTargetTimeMS;
	long			minTargetTimeMS;
    NSMutableArray	*performance[kEOTs];				// an array of LLBinomDist
    NSMutableArray	*performanceByTime[kEOTs];			// an array of LLBinomDist
    LLPlotView		*perfPlot;
    LLPlotView		*perfTimePlot;
    LLPlotView		*reactPlot;
    NSMutableArray	*reactTimes;						// an array of LLNormDist
	long			saccadeStateTimeMS;
    long			responseTimeMS;
    double			rtDist[kMaxDirChanges][kMaxRT];
//	StimParams		stimParams;
	unsigned long	stimStartTimeMS;
	unsigned long	targetOnTimeMS;
    NSMutableArray	*timeLabelArray;
	TrialDesc		trial;
    NSMutableArray	*xAxisLabelArray;
}

- (void)changeResponseTimeMS;
- (void)checkTimeParams;
- (void)checkParams;
- (LLHistView *)initHist:(LLViewScale *)scale data:(double *)data;
- (void)makeLabels;
- (void)makeTimeLabels;
- (void)positionPlots;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
