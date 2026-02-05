//
//  MTFSpikeController.h
//  MTFeature
//
//  Copyright (c) 2006. All rights reserved.
//

#include "MTF.h"

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored
#define kMaxSpikeMS			10000
#define kConditions			4

@interface MTFSpikeController : LLScrollZoomWindow {

	NSView			*documentView;
	long			experimentType;
    LLViewScale		*histScaling;
	LLHistView		*histNormViews[kMaxContrasts][kMaxContrasts];
	NSMutableArray	*histViews[kDirections];
    long			interstimDurMS;
    NSMutableArray	*labelArray;
	StimParams		lastStimParams;
    LLPlotView		*ratePlot;								// rate plot during attention task
    LLPlotView		*ratePlotPreferred;						// rate plot during normalization task
    LLPlotView		*ratePlotNull;							// rate plot during normalization task
    NSMutableArray	*rates[kDirections];					// arrays of LLNormDist for attention rate plot
    NSMutableArray	*ratesPreferred[kMaxContrasts];			// arrays of LLNormDist for normalization rate plot
    NSMutableArray	*ratesNull[kMaxContrasts];				// arrays of LLNormDist for normalization rate plot
    double			spikeHists[kDirections][kConditions][kMaxSpikeMS];
    double			spikeNormHists[kMaxContrasts][kMaxContrasts][kMaxSpikeMS];
    long			stimDurMS;
	StimParams		stimParams;
	long			spikeHistsN[kDirections][kConditions];
	long			spikeNormHistsN[kMaxContrasts][kMaxContrasts];
	NSMutableArray	*stimList;
	NSMutableArray	*stimTimes;
	TrialDesc		trial;
	long			trialStartTime;
	NSMutableData	*trialSpikes;
    NSMutableArray	*xAxisLabelArray;
	long			xAxisTickSpacing;
}

- (void)changeHistTimeMS;
- (void)checkParams;
- (void)initHist:(LLHistView *)h xAxisLabel:(BOOL)xLabel;
- (LLHistView *)initHistWithIndex:(long)index direction:(long)dir scaling:(LLViewScale *)scaling;
- (LLHistView *)initHistNormWithPIndex:(long)cP nIndex:(long)cN scaling:(LLViewScale *)scaling;
- (LLPlotView *)initRatePlot:(NSMutableArray **)plots label:(NSString *)label offset:(long)offset;
- (void)makeLabels;
- (void)positionPlots;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
- (void)tallyAttendResponses;
- (void)tallyNormalizeResponses;
- (void)updateExperiment;

@end

