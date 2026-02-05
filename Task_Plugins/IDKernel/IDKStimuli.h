/*
IDKStimuli.h
*/

#import "IDK.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLIntervalMonitor.h>
#import <Lablib/LLRDK.h>
#import <Lablib/LLRDKUniform.h>

@interface IDKStimuli : NSObject  <LLVisualStimOwner> {
}

@property (strong, readonly) NSArray<LLRDKUniform *>*dots;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property long noiseSign;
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
- (NSData *)noiseCohsForSide:(DotsSide)side;
- (NSData *)noiseTimesForSide:(DotsSide)side;
- (void)releaseStimuli;
- (BOOL)scaleDots;
- (void)startStimuli;
- (void)stopAllStimuli;

@end
