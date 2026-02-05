//
//  MSBehaviorView.h
//  Microstim
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2003. All rights reserved.
//

#include "MS.h"
#include "MSStateSystem.h"

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored
#define kMaxRT				1000

@interface MSBehaviorController : LLScrollZoomWindow {

	float			baseContentViewWidthPix;				// original width of view frame (and bounds)
	NSView			*documentView;
    LLPlotView		*intervalCorrectPlot;
	NSMutableArray  *intervalOneCorrect;				// an array of LLBinomDist
	NSMutableArray  *intervalOnePC;						// an array of LLBinomDist
	NSMutableArray  *intervalTwoCorrect;				// an array of LLBinomDist
    NSColor 		*highlightColor;
//    long			histHighlightIndex;
    NSMutableArray	*labelArray;
	StimParams		lastStimParams[kStimTypes];
	long			lastStimType;
    NSMutableArray	*performance[kEOTs];				// an array of LLBinomDist
    LLPlotView		*perfPlot;
	StimParams		stimParams[kStimTypes]; //sma:kStimTypes is 2: electrical and visual stimulus
	long			stimType;
    double			targetsOnTimeMS;
	TrialDesc		trial;
	Parameters		_myParameters; //sma commented as thinks its too confusing added by John Hendry 08/04/08
	Parameters		myParameters;
	StimDesc		stimDesc;//sma added
    NSMutableArray	*xAxisLabelArray;
}

- (void)checkParams;
- (void)makeLabels;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;


@end
