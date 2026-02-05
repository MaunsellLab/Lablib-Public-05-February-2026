//
//  MTANBSpikeController.h
//  MTAttendNormB
//
//  Copyright (c) 2009. All rights reserved.
//

#include "MTANB.h"

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored
#define kMaxSpikeMS			10000
#define kConditions			4
#define kPlotContrasts		2
#define kPlotStates			2

enum {kNormHists, kFeatureHists, kSpatialHists, kHistSets};

@interface MTANBSpikeController : LLScrollZoomWindow {
	
	NSView			*documentView;
	long			experimentType;
    LLViewScale		*histScaling;
	LLHistView		*histViews[kHistSets][kMaxContrasts][kMaxContrasts];
    long			interstimDurMS;
    NSMutableArray	*labelArray[kMaxContrasts];
	StimParams		lastStimParams;
	LLPlotView		*ratePlotFeature;						// rate plot during normalization task
    LLPlotView		*ratePlotNorm;							// rate plot during normalization task
    LLPlotView		*ratePlotSpatial;						// rate plot during normalization task
	NSMutableArray	*ratesFeature[kPlotStates];				// arrays of LLNormDist for feature attention plot
    NSMutableArray	*ratesSpatial[kPlotStates];				// arrays of LLNormDist for spatial attention plot
    NSMutableArray	*ratesNorm[kMaxContrasts];				// arrays of LLNormDist for normalization rate plot
    double			spikeHists[kNumStates][kMaxContrasts][kMaxContrasts][kMaxSpikeMS];
    long			stimDurMS;
	StimParams		stimParams;
	long			spikeHistsN[kNumStates][kMaxContrasts][kMaxContrasts];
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
- (LLHistView *)myInitHistWithScaling:(LLViewScale *)scaling doXAxisLabel:(BOOL)doLabel; 
- (void)makeLabels;
- (void)positionPlots;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
- (void)tallyResponses;

@end

