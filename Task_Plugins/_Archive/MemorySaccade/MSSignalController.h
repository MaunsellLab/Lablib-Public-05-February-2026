//
//  MSSignalController.h
//  MemorySaccade
//
//  Copyright (c) 2013-2020 All rights reserved.
//

#import "MS.h"

enum MSs {kDPrime = 0, kMemorySaccade, kDPrimeInvalid, kMemorySaccadeInvalid, kNumMSPlots};
enum OutcomePlots {kCorrect = 0, kWrong, kFailed, kBroke, kOutcomePlots};

#define kEOTs				(kEOTIgnored + 2)				// Plot EOT types up to ignored, + 1 for probes
#define kEOTProbeCorrect	(kEOTIgnored + 1)
#define kMaxRT				1000

extern NSString *MSSignalWindowVisibleKey;

@interface MSSignalController : LLScrollZoomWindow {
    
	BlockStatus		blockStatus;
	NSView			*documentView;
	NSColor 		*highlightColor;
    long			highlightedPointIndex;
	long			highlightedPlotIndex;
    LLPlotView		*hitPlot[1];
    NSMutableArray	*hits[kOutcomePlots];              // an array of LLBinomDist
    NSMutableArray	*labelArray;
	BlockStatus		lastBlockStatus;
	long			lastMaxTargetTimeMS;
	long			lastMinTargetTimeMS;
    float           maxOriChangeDeg;
    float           minOriChangeDeg;
    LLPlotView		*MSPlot[kMaxPositions];                                    // signal detection plots
    long            MSResult;
    long            incompleteCode;
    NSMutableArray	*signals[kMaxPositions][kNumMSPlots];                      // signals for MS: d' and criterion
    TaskSetting     taskSetting;
	unsigned long	stimStartTimeMS;
    NSMutableArray	*timeLabelArray;
	TrialDesc		trial;
    NSMutableArray	*xAxisLabelArray;
}

- (void)checkParams;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
