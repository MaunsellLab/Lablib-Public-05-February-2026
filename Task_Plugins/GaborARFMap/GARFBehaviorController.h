//
// GARFBehaviorController.h
// GaborARFMap
//
// Copyright 2006-2026 All rights reserved.
//

#import "GARF.h"
#import <Lablib/LLScrollZoomWindow.h>
#import <Lablib/LLHistView.h>
#import <Lablib/LLViewScale.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLStandardDataEvents.h>

#define kEOTs				(kEOTIgnored + 2)				// Plot EOT types up to ignored, + 1 for probes
#define kEOTProbeCorrect	(kEOTIgnored + 1)
#define kMaxRT				1000

@interface GARFBehaviorController : LLScrollZoomWindow {

	NSView			*documentView;
    LLHistView		*hist[kMaxOriChanges];
    LLViewScale		*histScaling;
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
    long            reactTimeMS;
    NSMutableArray	*reactTimes;						// an array of LLNormDist
    long			responseTimeMS;
    double			rtDist[kMaxOriChanges][kMaxRT];
	long            stimStartTimeMS;
	long            targetOnTimeMS;
    long            timeIndex;
    NSMutableArray	*timeLabelArray;
    NSMutableArray	*xAxisLabelArray;
}

- (void)changeResponseTimeMS;
- (void)checkTimeParams;
- (void)checkParams;
- (LLHistView *)myInitHist:(LLViewScale *)scale data:(double *)data;
- (void)makeLabels;
- (void)makeTimeLabels;
- (void)positionPlots;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
