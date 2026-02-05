//
// OKBehaviorController.h
// OKernel
//
// Copyright 2016-2026 All rights reserved.
//

#import "OK.h"
#import <Lablib/LLScrollZoomWindow.h>
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLViewScale.h>
#import <Lablib/LLStandardDataEvents.h>

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored, + 1 for probes
#define kMaxRTMS				1000

@interface OKBehaviorController : LLScrollZoomWindow {

	BlockStatus		blockStatus;
    long            currentStimIndex;
	NSView			*documentView;
    LLHistView		*hist[kMaxVisStim];
    LLViewScale		*histScaling;
    long			changeHighlightIndex;
    NSMutableArray	*labelArray;
	BlockStatus		lastBlockStatus;
    NSMutableArray  *performance[kEOTs];                // an array of LLBinomDist
    NSMutableArray  *performanceCorr[kMaxOptoType];       // special arrays for perf on stim/no-stim trials
    LLPlotView		*perfPlot;
    LLPlotView		*reactPlot;
    long            reactTimeMS;
    NSMutableArray	*reactTimes[kMaxOptoType];            // arrays of LLNormDist
    long			responseLimitMS;
    double          rtDist[kMaxVisStim][kMaxRTMS];
    double          rtStimDist[kMaxVisStim][kMaxRTMS];
    StimSetting     stimSetting;
    long            stimStartTimeMS;
    long            targetTimeIndices;
    NSMutableArray	*timeLabelArray;
	TrialDesc		trial;
    NSMutableArray	*xAxisValueLabels;
    NSMutableArray	*xAxisDelayLabels;
}

- (void)changeResponseTimeMS;
- (void)checkParams;
- (LLHistView *)initializeHistogram:(LLViewScale *)scale data:(double *)data stimData:(double *)stimData;
- (void)makeLabels;
- (void)makeTimeLabels;
- (void)positionPlots;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
