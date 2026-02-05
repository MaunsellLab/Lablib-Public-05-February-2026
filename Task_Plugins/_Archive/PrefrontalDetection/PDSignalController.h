//
//  PDSignalController.h
//  PrefrontalDetection
//
//  Copyright (c) 2013. All rights reserved.
//

#import "PD.h"

enum Valids {kValid = 0, kInvalid, kValids};
enum PDs {kDPrime = 0, kPrefrontalDetection, kDPrimeInvalid, kPrefrontalDetectionInvalid, kNumPDPlots};
enum OutcomePlots {kPDBroke = kOutcomes, kPDIgnored, kPDMisdirected, kOutcomePlots};

#define kEOTs				(kEOTIgnored + 2)				// Plot EOT types up to ignored, + 1 for probes
#define kEOTProbeCorrect	(kEOTIgnored + 1)
#define kMaxRT				1000

extern NSString *PDSignalWindowVisibleKey;

@interface PDSignalController : LLScrollZoomWindow {
    
	BlockStatus		blockStatus;
	NSView			*documentView;
	NSColor 		*highlightColor;
    long			highlightedPointIndex;
	long			highlightedPlotIndex;
    LLPlotView		*hitPlot[kLocations];
    NSMutableArray	*hits[kLocations][kValids][kOutcomePlots];              // an array of LLBinomDist
    NSMutableArray	*labelArray;
	BlockStatus		lastBlockStatus;
	long			lastMaxTargetTimeMS;
	long			lastMinTargetTimeMS;
    float           maxOriChangeDeg;
    float           minOriChangeDeg;
    LLPlotView		*PDPlot[kLocations];                                    // signal detection plots
    long            SDResult;
    long            incompleteCode;
    NSMutableArray	*signals[kLocations][kNumPDPlots];                      // signals for PD: d' and criterion
    StimSetting     stimSetting;
	unsigned long	stimStartTimeMS;
    NSMutableArray	*timeLabelArray;
	TrialDesc		trial;
    NSMutableArray	*xAxisLabelArray;
}

- (void)checkParams;
- (void)reportPerformance;
- (void)reset:(NPData *)eventData eventTime:(NSNumber *)eventTime;
- (long)plotPointForChangeDeg;
- (NSString *)titleForPlot:(long)plotIndex;
- (NSString *)titleForLocation:(long)loc;
- (float)valueForChangeIndex:(long)index;

@end
