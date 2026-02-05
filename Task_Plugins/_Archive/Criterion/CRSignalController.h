//
//  CPSignalController.h
//  Criterion
//
//  Copyright (c) 2013. All rights reserved.
//

#import "CR.h"

enum Outcomes {kHit = 0, kFA, kMiss, kCR, kOutcomes};
enum Valids {kValid = 0, kInvalid, kValids};
enum SDs {kDPrime = 0, kCriterion, kDPrimeInvalid, kCriterionInvalid, kNumSDs};

#define kEOTs				(kEOTIgnored + 2)				// Plot EOT types up to ignored, + 1 for probes
#define kEOTProbeCorrect	(kEOTIgnored + 1)
#define kMaxRT				1000

extern NSString *CRSignalWindowVisibleKey;

@interface CRSignalController : LLScrollZoomWindow {
    
	BlockStatus		blockStatus;
	NSView			*documentView;
	NSColor 		*highlightColor;
    long			highlightedPointIndex;
	long			highlightedPlotIndex;
    NSMutableArray	*labelArray;
	BlockStatus		lastBlockStatus;
	long			lastMaxTargetTimeMS;
	long			lastMinTargetTimeMS;
	long			minTargetIndex;
    NSMutableArray	*performance[kLocations][kValids][kOutcomes];		// an array of LLBinomDist
    LLPlotView		*perfPlot[kLocations];
    LLPlotView		*SDPlot[kLocations];                                // signal detection plots
    NSMutableArray	*signals[kLocations][kNumSDs];                      // signals for SD: d' and criterion
    NSMutableArray  *stimDescs;
    StimSetting     stimSetting;
	unsigned long	stimStartTimeMS;
    NSMutableArray  *stimTimes;
	unsigned long	targetOnTimeMS;
    NSMutableArray	*timeLabelArray;
	TrialDesc		trial;
    NSMutableArray	*xAxisLabelArray;
}

- (void)checkParams;
- (void)reportPerformance;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
- (NSString *)titleForPlot:(long)plotIndex;
- (NSString *)titleForLocation:(long)loc;

@end
