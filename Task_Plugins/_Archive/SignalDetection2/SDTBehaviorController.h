//
//  SDTBehaviorController.h
//  SignalDetection2
//
//  Copyright (c) 2006. All rights reserved.
//

#include "SDT.h"

#define kEOTs				(kEOTIgnored + 2)				// Plot EOT types up to ignored, + 1 for probes
#define kEOTProbeCorrect	(kEOTIgnored + 1)
#define kMaxRT				1000

@interface SDTBehaviorController : LLScrollZoomWindow {

	BlockStatus		blockStatus;
    long            currentStimIndex;
	NSView			*documentView;
    LLHistView		*hist[kMaxOriChanges];
    LLViewScale		*histScaling;
    NSColor 		*highlightColor;
    long			changeHighlightIndex;
    NSMutableArray	*labelArray;
	BlockStatus		lastBlockStatus;
    NSMutableArray	*performance[kEOTs];				// an array of LLBinomDist
    LLPlotView		*perfPlot;
    LLPlotView		*reactPlot;
    NSMutableArray	*reactTimes;						// an array of LLNormDist
	long			saccadeStartTimeMS;
    StimSetting     stimSetting;
    long			responseTimeMS;
    double			rtDist[kMaxOriChanges][kMaxRT];
    long            stimStartTimeMS;
    long            targetTimeIndices;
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
