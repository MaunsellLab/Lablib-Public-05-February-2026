//
// PRFSpikeController.h
// PlaidRFMap
//
// Copyright 2006-2025. All rights reserved.
//

#import "PRF.h"
#import <Lablib/LLHistView.h>

#define kHists                  4
#define kMaxSpikeMS				10000
#define kNumLines               3
#define kNumSpikes              2

@interface PRFSpikeController : LLScrollZoomWindow {

	BlockStatus		blockStatus;
	NSView			*documentView;
    NSColor         *highlightColor;
    long            prestimMS;
    long            poststimMS;
    NSMutableArray  *rates[kNumLines];                      // LLNormDist for plotting
	unsigned		referenceOnTimeMS;                      // onset time of reference direction
    long			stimDurMS;
    double          spikeHists[kHists][kMaxSpikeMS];
    long            spikeN[kHists];
	unsigned long	stimOnTimeMS;
	TrialDesc		trial;
    short           trialSpikes[kMaxSpikeMS];
	long            trialStartTimeAbs;
}

@property (retain) NSMutableArray   *contrastTickLabels;
@property (retain) LLHeatMapView    *heatMaps;
@property (retain) NSMutableArray   *heatMapRates;              // LLNormDist for plotting
@property (retain) LLViewScale      *histScaling;
@property (retain) NSMutableArray   *histViews;
@property (retain) LLPlotView       *ratePlots;
@property (retain) NSMutableArray   *xAxisLabels;
@property (retain) NSMutableArray   *yContrastTickLabels;

- (void)checkParams;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end

