//
//  MSSBehaviorView.h
//  MicrostimStaircase
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2003. All rights reserved.
//

#include "MSS.h"
#include "MSSStateSystem.h"

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored
#define kMaxRT				1000

@interface MSSBehaviorController : LLScrollZoomWindow {

	float			baseContentViewWidthPix;			// original width of view frame (and bounds)
	NSView			*documentView;
    LLPlotView		*intervalCorrectPlot;
	NSMutableArray  *intervalOneCorrect;				// an array of LLBinomDist
	NSMutableArray  *intervalOnePC;						// an array of LLBinomDist
	NSMutableArray  *intervalTwoCorrect;				// an array of LLBinomDist
    NSColor 		*highlightColor;
    long			histHighlightIndex;
    NSMutableArray	*labelArray;
	float			lastMaxStim;
	float			lastMinStim;
	long			lastStimType;
	float			maxContrast;
	float			maxCurrent;
	float			minContrast;
	float			minCurrent;
	LLPlotView		*nPlot;
    NSMutableArray	*n;									// an array of LLNormDist for count of tests
    NSMutableArray	*performance[kEOTs];				// an array of LLBinomDist
    LLPlotView		*perfPlot;
    LLPlotView		*reactPlot;
    NSMutableArray	*reactTimes;						// an array of LLNormDist
    long			responseTimeMS;
	long			stimType;
    double			targetsOnTimeMS;
	LLPlotView		*thresholdPlot;
    NSMutableArray	*thresholds;						// an array of LLNormDist
	TrialDesc		trial;
    NSMutableArray	*xAxisLabelArray;
	long			xAxisTickSpacing;
}

- (void)checkParams;
- (void)makeLabels;
- (void)positionPlots;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
- (void)targetsOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
