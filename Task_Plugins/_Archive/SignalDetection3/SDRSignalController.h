//
//  SDRSignalController.h
//  SignalDetection3
//
//  Copyright (c) 2013. All rights reserved.
//

#import "SDR.h"

enum Valids {kValid = 0, kInvalid, kValids};
enum SDRs {kDPrime = 0, kSignalDetection3, kDPrimeInvalid, kSignalDetection3Invalid, kNumSDPlots};
enum OutcomePlots {kSDBroke = kOutcomes, kSDIgnored, kOutcomePlots};

#define kEOTs				(kEOTIgnored + 2)				// Plot EOT types up to ignored, + 1 for probes
#define kEOTProbeCorrect	(kEOTIgnored + 1)
#define kMaxRT				1000

extern NSString *SDRSignalWindowVisibleKey;

@interface SDRSignalController : LLScrollZoomWindow {
    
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
    LLPlotView		*SDRPlot[kLocations];                                    // signal detection plots
    long            SDRResult;
    NSMutableArray	*signals[kLocations][kNumSDPlots];                      // signals for SDR: d' and criterion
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
