/*
IDNStimuli.h
*/

#import "IDN.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLIntervalMonitor.h>
#import <Lablib/LLRandomDots.h>

@interface IDNStimuli : NSObject  <LLVisualStimOwner> {
}

@property (strong, readonly) LLRandomDots *dots;
@property BOOL stimActive;
@property (readonly, strong) LLFixTarget *fixSpot;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property BOOL targetDisplayOn;
@property BOOL targetsOn;
@property (strong, readonly) NSMutableArray *targetSpots;

@property double trialStartTimeS;

- (void)displayTarget;
- (void)fixSpotOn:(float)luminance;
- (void)makeStimuli;
- (void)releaseStimuli;
- (BOOL)scaleDots;
- (void)setTargetsOn;
- (void)startDots;
- (void)stopAllStimuli;

@end
