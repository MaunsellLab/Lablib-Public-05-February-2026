//
//  CUBehaviorController.h
//  CuedUncued
//
//  Copyright (c) 2006. All rights reserved.
//

#include "CU.h"

#define kEOTs				(kEOTIgnored + 3)				// Plot EOT types up to ignored, + 1 for probes
#define kEOTInvalidCorrect	(kEOTIgnored + 1)
#define kEOTUncuedCorrect	(kEOTIgnored + 2)
#define kMaxRT				1000

extern NSString *CUBehaviorWindowVisibleKey;

@interface CUBehaviorController : LLScrollZoomWindow {

	BlockStatus		blockStatus;
	NSView			*documentView;
    LLHistView		*hist[kMaxChanges];
	NSColor 		*highlightColor;
    long			highlightedPointIndex;
	long			highlightedPlotIndex;
    NSMutableArray	*labelArray;
	BlockStatus		lastBlockStatus;
	long			lastMaxTargetTimeMS;
	long			lastMinTargetTimeMS;
	long			maxTargetTimeMS;
	long			minTargetTimeMS;
    NSMutableArray	*performance[kLocations][kEOTs];		// an array of LLBinomDist
    NSMutableArray	*performanceByTime[kLocations][kEOTs + 1];	// an array of LLBinomDist
    LLPlotView		*perfPlot[kLocations];
    LLPlotView		*perfTimePlot[kLocations];
    LLPlotView		*reactPlot[kLocations];
    NSMutableArray	*reactTimesInvalid[kLocations];			// an array of LLNormDist
    NSMutableArray	*reactTimesValid[kLocations];			// an array of LLNormDist
    NSMutableArray	*reactTimesUncued[kLocations];			// an array of LLNormDist
    long			responseTimeMS;
    double			rtDist[kLocations][kMaxChanges][kMaxRT];
	long			saccadeStartTimeMS;
	unsigned long	stimStartTimeMS;
	unsigned long	targetOnTimeMS;
    long            taskType;
    NSMutableArray	*timeLabelArray;
	TrialDesc		trial;
    NSMutableArray	*xAxisLabelArray;
}

- (void)changeResponseTimeMS;
- (void)checkTimeParams;
- (void)checkParams;
- (id)initForTask;
- (LLHistView *)histogramInit:(LLViewScale *)scale data0:(double *)data0 data1:(double *)data1;
- (void)makeLabels;
- (void)makeTimeLabels;
- (void) moreInitialization;
- (void)positionPlots;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
