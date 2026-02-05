/*
IDOStimuli.h
*/

#import "IDO.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLIntervalMonitor.h>
#import <Lablib/LLRandomDots.h>

@interface IDOStimuli : NSObject  <LLVisualStimOwner> {
}

@property (strong, readonly) LLRandomDots *dots;
@property BOOL stimActive;
@property BOOL FAStimActive;
@property (readonly, strong) LLFixTarget *fixSpot;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property BOOL targetViewOn;

@property double trialStartTimeS;

- (void)fixSpotOn:(float)luminance;
-(void)makeStimuli:(TrialDesc)trial;
- (void)releaseStimuli;
- (BOOL)scaleDots;
- (void)startDots;
- (void)startFAView;
- (void)startTargetView;
- (void)stopAllStimuli;

@end
