//
// ASTSignalController.h
// AttendTuning
//
// Copyright 2013-2026. All rights reserved.
//

#import "AST.h"

enum Valids {kValid = 0, kInvalid, kValids};
enum ASTs {kDPrime = 0, kAttendTuning, kDPrimeInvalid, kAttendTuningInvalid, kNumSDPlots};
enum OutcomePlots {kSDBroke = kOutcomes, kSDIgnored, kOutcomePlots};

#define kEOTs                (kEOTIgnored + 2)                // Plot EOT types up to ignored, + 1 for probes
#define kEOTProbeCorrect    (kEOTIgnored + 1)
#define kMaxRT                1000

extern NSString *ASTSignalWindowVisibleKey;

@interface ASTSignalController : LLScrollZoomWindow {
    
    BlockStatus        IDBlockStatus;
    NSView            *documentView;
    NSColor           *highlightColor;
    long              highlightedPointIndex;
    long              highlightedPlotIndex;
    LLPlotView        *hitPlot[kLocations];
    NSMutableArray    *hits[kLocations][kValids][kOutcomePlots];              // an array of LLBinomDist
    NSMutableArray    *labelArray;
    BlockStatus        lastBlockStatus;
    long               lastMaxTargetTimeMS;
    long               lastMinTargetTimeMS;
    float              maxOriChangeDeg;
    float              minOriChangeDeg;
    LLPlotView        *ASTPlot[kLocations];                                    // signal detection plots
    long               ASTResult;
    NSMutableArray    *signals[kLocations][kNumSDPlots];                      // signals for AST: d' and criterion
    StimSetting        stimSetting;
    unsigned long      stimStartTimeMS;
    NSMutableArray    *timeLabelArray;
    TrialDesc          trial;
    NSMutableArray    *xAxisLabelArray;
}

- (void)checkParams;
- (void)reportPerformance;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
@property (NS_NONATOMIC_IOSONLY, readonly) long plotPointForChangeDeg;
- (NSString *)titleForPlot:(long)plotIndex;
- (NSString *)titleForLocation:(long)loc;
- (float)valueForChangeIndex:(long)index;

@end
