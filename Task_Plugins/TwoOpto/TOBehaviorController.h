//
// TOBehaviorController.h
// TwoOpto
//
// Copyright 2016-2026 All rights reserved.
//

#import "TO.h"
#import <Lablib/LLScrollZoomWindow.h>
#import <Lablib/LLHistView.h>
#import <Lablib/LLViewScale.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLStandardDataEvents.h>

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored, + 1 for probes
#define kMaxRTMS				1000

@interface TOBehaviorController : LLScrollZoomWindow {

	BlockStatus		blockStatus;
    long            currentStimIndex;
	NSView			*documentView;
    LLHistView		*hist[kMaxStimuli];
    LLViewScale		*histScaling;
    long			changeHighlightIndex;
	BlockStatus		lastBlockStatus;
    NSMutableArray	*performance[kEOTs];				// an array of LLBinomDist
    LLPlotView		*perfPlot;
    LLPlotView		*reactPlot;
    long            reactTimeMS;
    NSMutableArray	*reactTimes;						// an array of LLNormDist
    double			rtDist[kMaxStimuli][kMaxRTMS];
    StimSetting     stimSetting;
    long            stimStartTimeMS;
    long            targetTimeIndices;
    NSMutableArray	*timeLabelArray;
	TrialDesc		trial;
    NSMutableArray	*xAxisContrastLabels;
}

@end
