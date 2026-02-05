//
//  OPABehaviorController.h
//  OptiPulse2
//
//  Copyright (c) 2016-2020 All rights reserved.
//

#import "OPA.h"

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored, + 1 for probes
#define kMaxRTMS				1000

@interface OPABehaviorController : LLScrollZoomWindow {

	BlockStatus		blockStatus;
    long            currentStimIndex;
	NSView			*documentView;
    float           falseHitRate;
    NSMutableArray  *heatMapRTs;
    LLHistView		*hist[kMaxStim];
    LLViewScale		*histScaling;
    NSColor 		*highlightColor;
    long			changeHighlightIndex;
    NSMutableArray	*labelArray;
	BlockStatus		lastBlockStatus;
    NSMutableArray  *performance[kEOTs];                // an array of LLBinomDist
    NSMutableArray  *performanceCorr[kMaxDelays];       // special arrays for perf on stim/no-stim trials
    LLPlotView		*perfPlot;
    LLHeatMapView   *reactHeatMap;
    LLPlotView		*reactPlot;
    long            reactTimeMS;
    NSMutableArray	*reactTimes[kMaxDelays];            // arrays of LLNormDist
    long			responseLimitMS;
    double          rtDist[kMaxStim][kMaxRTMS];
    double          rtStimDist[kMaxStim][kMaxRTMS];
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
