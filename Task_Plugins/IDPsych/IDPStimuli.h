/*
IDPStimuli.h
*/

#import "IDP.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLIntervalMonitor.h>
#import <Lablib/LLRandomDots.h>

@interface IDPStimuli : NSObject  <LLVisualStimOwner> {
}

@property (strong, readonly) NSMutableArray *dots;
@property (readonly, strong) LLFixTarget *fixSpot;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property BOOL targetOn;
@property double trialStartTimeS;

- (void)fixSpotOn:(float)luminance;
- (void)makeStimuli;
- (void)releaseStimuli;
- (void)startStimuli;
- (void)stopAllStimuli;

@end
