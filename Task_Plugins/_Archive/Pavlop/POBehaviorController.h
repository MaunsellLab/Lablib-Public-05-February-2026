//
// POBehaviorController.h
// Pavlop
//
// Copyright 2016-2025 All rights reserved.
//

#import "PO.h"
#import <Lablib/LLScrollZoomWindow.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLViewScale.h>

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored, + 1 for probes
#define kMaxRTMS				1000

@interface POBehaviorController : LLScrollZoomWindow {

	BlockStatus		blockStatus;
    long            currentStimIndex;
	NSView			*documentView;
    LLHistView		*hist[kMaxStimuli];
    LLViewScale		*histScaling;
    long			changeHighlightIndex;
    NSMutableArray	*labelArray;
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
    BOOL            useContrastLabels;
    NSMutableArray	*xAxisContrastLabels;
}

@end
