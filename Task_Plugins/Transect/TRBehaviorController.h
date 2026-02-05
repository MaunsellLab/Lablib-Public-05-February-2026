//
// TRBehaviorController.h
// Transect
//
// Copyright 2016-2026 All rights reserved.
//

#import "TR.h"
#import <Lablib/LLScrollZoomWindow.h>
#import <Lablib/LLPlotView.h>

@interface TRBehaviorController : LLScrollZoomWindow {

    long            aziHighlightIndex;
    NSMutableArray  *aziLabels;
    LLPlotView      *aziPlot;
    NSMutableArray  *aziPlots;                  // NSArray of NSArrays of LLNormDist
	TRBlockStatus	blockStatus;
    long            contrastHighlightIndex;
    NSMutableArray  *contrastLabels;
    LLPlotView      *contrastPlot;
    NSMutableArray  *contrastPlots;             // NSArray of NSArrays of LLNormDist
	NSView			*documentView;
    long            eleHighlightIndex;
    NSMutableArray  *eleLabels;
    LLPlotView      *elePlot;
    NSMutableArray  *elePlots;                  // NSArray of NSArrays of LLNormDist
	TRBlockStatus	lastStatus;
    StimDesc        stimDesc;
	TrialDesc		trial;
}

@end
