//
//  OPSignalController.h
//  OptiPulse
//
//  Copyright (c) 2013. All rights reserved.
//

#import "OP.h"

enum OPs {kDPrime = 0, kOptiPulse, kNumSDPlots};
enum OutcomePlots {kSDBroke = kOutcomes, kSDIgnored, kOutcomePlots};

#define kEOTs				(kEOTIgnored + 2)				// Plot EOT types up to ignored, + 1 for probes
#define kEOTProbeCorrect	(kEOTIgnored + 1)
#define kMaxRT				1000

extern NSString *OPSignalWindowVisibleKey;

@interface OPSignalController : LLScrollZoomWindow {
    
	BlockStatus		blockStatus;
	NSView			*documentView;
	NSColor 		*highlightColor;
    long			highlightedPointIndex;
	long			highlightedPlotIndex;
    LLPlotView		*hitPlot[kLocations];
    NSMutableArray	*hits[kLocations][1][kOutcomePlots];              // an array of LLBinomDist
    NSMutableArray	*labelArray;
	BlockStatus		lastBlockStatus;
	long			lastMaxTargetTimeMS;
	long			lastMinTargetTimeMS;
    float           maxOriChangeDeg;
    float           minOriChangeDeg;
    LLPlotView		*OPPlot[kLocations];                                    //  plots
    long            OPResult;
    NSMutableArray	*signals[kLocations][kNumSDPlots];                      // signals for OP: d' and criterion
    StimSetting     stimSetting;
	unsigned long	stimStartTimeMS;
    NSMutableArray	*timeLabelArray;
	TrialDesc		trial;
    NSMutableArray	*xAxisLabelArray;
}

- (void)checkParams;
- (void)reportPerformance;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
- (long)plotPointForChangeDeg;
- (NSString *)titleForPlot:(long)plotIndex;
- (NSString *)titleForLocation:(long)loc;
- (float)valueForChangeIndex:(long)index;

@end
