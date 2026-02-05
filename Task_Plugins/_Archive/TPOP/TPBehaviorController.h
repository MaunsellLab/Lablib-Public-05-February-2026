//
//  TPBehaviorController.h
//  TPOP
//
//  Copyright (c) 2016-2020 All rights reserved.
//

#import "TP.h"

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored, + 1 for probes
#define kMaxRTMS				1000

@interface TPBehaviorController : LLScrollZoomWindow {

	BlockStatus		blockStatus;
    long            currentStimIndex;
	NSView			*documentView;
    LLHistView		*hist[kMaxStimuli];
    LLViewScale		*histScaling;
    NSColor 		*highlightColor;
    long			changeHighlightIndex;
    NSMutableArray	*labelArray;
	BlockStatus		lastBlockStatus;
    NSMutableArray	*performance[kEOTs];				// an array of LLBinomDist
    LLPlotView		*perfPlot;
    LLPlotView		*reactPlot;
    long            reactTimeMS;
    NSMutableArray	*reactTimes;						// an array of LLNormDist
    long			responseLimitMS;
    double			rtDist[kMaxStimuli][kMaxRTMS];
    StimSetting     stimSetting;
    long            stimStartTimeMS;
    long            targetTimeIndices;
    NSMutableArray	*timeLabelArray;
	TrialDesc		trial;
    NSMutableArray	*xAxisContrastLabels;
    NSMutableArray	*xAxisDelayLabels;
}

- (void)changeResponseTimeMS;
- (void)checkParams;
- (LLHistView *)initializeHistogram:(LLViewScale *)scale data:(double *)data;
- (void)makeLabels;
- (void)makeTimeLabels;
- (void)positionPlots;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
