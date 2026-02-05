//
//  CPBehaviorController.h
//  OrientationChange
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CP.h"

enum Outcomes {kHit = 0, kFA, kHitInvalid, kFAInvalid, kOutcomes};
enum SDs {kDPrime = 0, kCriterion, kDPrimeInvalid, kCriterionInvalid, kNumSDs};

#define kEOTs				(kEOTIgnored + 2)				// Plot EOT types up to ignored, + 1 for probes
#define kEOTProbeCorrect	(kEOTIgnored + 1)
#define kMaxRT				1000

extern NSString *CPBehaviorWindowVisibleKey;

@interface CPBehaviorController : LLScrollZoomWindow {
    
	BlockStatus		blockStatus;
	NSView			*documentView;
	NSColor 		*highlightColor;
    long			highlightedPointIndex;
	long			highlightedPlotIndex;
    NSMutableArray	*labelArray;
	BlockStatus		lastBlockStatus;
	long			lastMaxTargetTimeMS;
	long			lastMinTargetTimeMS;
	long			maxTargetTimeMS;
	long			minTargetTimeMS;
    NSMutableArray	*performance[kNumStates][kOutcomes];		// an array of LLBinomDist
    LLPlotView		*perfPlot[kNumStates];
    LLPlotView		*SDPlot[kNumStates];                        // signal detection plots
    NSMutableArray	*signals[kNumStates][kNumSDs];                    // signals for SD: d' and criterion
	unsigned long	stimStartTimeMS;
	unsigned long	targetOnTimeMS;
    NSMutableArray	*timeLabelArray;
	TrialDesc		trial;
    NSMutableArray	*xAxisLabelArray;
}

- (void)checkParams;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
- (NSString *)titleForPlot:(long)plotIndex;
- (NSString *)titleForState:(long)stateIndex;

@end
