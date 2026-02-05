/*
IDRStimuli.h
*/

#import "IDR.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLIntervalMonitor.h>
#import <Lablib/LLRDK.h>
#import <Lablib/LLRDKMixture.h>

@interface IDRStimuli : NSObject  <LLVisualStimOwner> {
}

@property (strong, readonly) NSArray<LLRDKMixture *>*dots;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property long prefNoiseSign;
@property long probeNoiseSign;
@property BOOL targetsOn;
@property BOOL targetView;
@property (strong, readonly) NSArray *targetSpots;
@property double trialStartTimeS;

- (void)doFixSpotSettings:(ChangeType)changeType;
- (RDKData *)dotsData:(DotsSide)dotsSide;
- (void)displayTarget;
- (void)fixSpotAlpha:(float)alpha;
- (void)fixSpotOn:(float)alpha;
- (void)makeStimuli;
- (NSData *)noisePrefCohsForSide:(DotsSide)side;
- (NSData *)noiseProbeCohsForSide:(DotsSide)side;
- (NSData *)noiseTimesForSide:(DotsSide)side;
- (void)releaseStimuli;
- (float)roundedNoiseFrameMS;
- (BOOL)scaleDots;
- (void)startStimuli;
- (void)stopAllStimuli;

@end
