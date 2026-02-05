//
// STCBehaviorView.h
// Staircase
//
// Copyright 2018-2026 All rights reserved.
//

#import "STC.h"
#import <Lablib/LLPlotView.h>
#import <Lablib/LLScrollZoomWindow.h>
#import <Lablib/LLStandardDataEvents.h>

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored
#define kMaxRT				1000

@interface STCBehaviorController : LLScrollZoomWindow {

	float			baseContentViewWidthPix;			// original width of view frame (and bounds)
    BlockStatus     blockStatus;
    BlockStatus     lastBlockStatus;
	NSView			*documentView;
    long			histHighlightIndex;
    NSMutableArray	*labelArray;
	LLPlotView		*nPlot;
    NSMutableArray	*n;									// an array of LLNormDist for count of tests
    NSMutableArray	*performance[kEOTs];				// an array of LLBinomDist
    LLPlotView		*perfPlot;
    LLPlotView		*reactPlot;
    NSMutableArray	*reactTimes;						// an array of LLNormDist
    long			reactTimeMS;
    long            stimulusBin;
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

@end
