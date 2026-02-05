//
// OKPBehaviorController.h
// OKPower
//
// Copyright 2016-2026 All rights reserved.
//

#import "OKP.h"
#import <Lablib/LLScrollZoomWindow.h>
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLViewScale.h>
#import <Lablib/LLStandardDataEvents.h>

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored, + 1 for probes
#define kMaxRTMS				1000

@interface OKPBehaviorController : LLScrollZoomWindow {

	BlockStatus		blockStatus;
    long            currentStimIndex;
	NSView			*documentView;
    LLHistView		*hist[kMaxVisStim];
    LLViewScale		*histScaling;
    long			changeHighlightIndex;
    NSMutableArray	*labelArray;
	BlockStatus		lastBlockStatus;
    NSMutableArray  *performance[kEOTs];                // an array of LLBinomDist
    NSMutableArray  *performanceCorr[kNumOptoMW];       // special arrays for perf on stim/no-stim trials
    LLPlotView		*perfPlot;
    LLPlotColors    *plotColors;
    LLPlotView		*reactPlot;
    long            reactTimeMS;
    NSMutableArray	*reactTimes[kNumOptoMW];            // arrays of LLNormDist
    long			responseLimitMS;
    double          rtStimDists[kMaxVisStim][kNumOptoMW][kMaxRTMS];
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
- (void)makeLabels;
- (void)makeTimeLabels;
- (void)positionPlots;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
