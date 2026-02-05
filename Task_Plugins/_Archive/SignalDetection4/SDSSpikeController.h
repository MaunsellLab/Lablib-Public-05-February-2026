//
//  SDSSpikeController.h
//  SignalDetection4
//
//  Copyright 2006-2024. All rights reserved.
//

#include "SDS.h"

#define kMaxSpikeMS				10000

@interface SDSSpikeController : LLScrollZoomWindow {

	BlockStatus		IDBlockStatus;
	NSView			*documentView;
    LLViewScale		*histScaling;
    //LLHistView      *hist[kMaxOriChanges];
    NSMutableArray	*histViews;
    NSMutableArray	*attRates;								// an array of LLNormDist
    long			interstimDurMS;
    NSMutableArray	*labelArray;
	BlockStatus		lastBlockStatus;
	StimParams		lastStimParams;
    LLPlotView		*ratePlot;
    NSMutableArray	*rates[kLocations];						// arrays of LLNormDist for plotting
	unsigned		referenceOnTimeMS;				// onset time of reference direction (stimulus right before target)
	double			spikeHists[kLocations][kMaxOriChanges][kMaxSpikeMS];
    long			stimDurMS;
	long			spikeHistsN[kLocations][kMaxOriChanges];
	float			spikePeriodMS;
	TrialDesc		trial;
	unsigned long	trialStartTime;
	NSMutableData	*trialSpikes;
    NSMutableArray	*xAxisLabelArray;

    NSColor 		*highlightColor;
    long			histHighlightIndex;
	
}

- (void)changeHistTimeMS;
- (void)checkParams;
- (LLHistView *)initializeHistogram:(LLViewScale *)scale data0:(double *)data0 data1:(double *)data1;
- (void)makeLabels;
- (void)positionPlots;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end

