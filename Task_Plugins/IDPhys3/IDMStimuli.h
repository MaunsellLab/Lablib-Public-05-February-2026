/*
IDMStimuli.h
*/

#import "IDM.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLIntervalMonitor.h>
#import <Lablib/LLRDK.h>
#import <Lablib/LLRDKUniform.h>

@interface IDMStimuli : NSObject  <LLVisualStimOwner> {
}

@property (strong, readonly) NSArray<LLRDKUniform *>*dots;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property BOOL targetsOn;
@property BOOL targetView;
@property (strong, readonly) NSArray *targetSpots;
@property double trialStartTimeS;

- (void)doFixSpotSettings:(ChangeType)changeType;
- (RDKData *)dotsData:(DotsSide)dotsSide;
- (void)displayTarget;
- (void)fixSpotAlpha:(float)alpha;
- (void)fixSpotOn:(float)alpha;
- (void)makeStimuli:(TrialDesc)trial;
- (void)newFrozenDots;
- (void)releaseStimuli;
- (BOOL)scaleDots;
- (void)startStimuli;
- (void)stopAllStimuli;

@end
