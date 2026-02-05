/*
MTSStimuli.h
*/

#import "MTS.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLIntervalMonitor.h>

@interface MTSStimuli : NSObject<LLVisualStimOwner> {
}

@property (readonly, strong) LLFixTarget *fixSpot;
@property (strong, readonly) LLGabor *taskGabor;
@property (strong, readonly) LLGabor *RFGabor;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property BOOL targetOn;
@property long targetOnFrame;
@property double trialStartTimeS;

- (void)displayTarget;
- (void)fixSpotOn;
- (void)makeStimLists;
- (void)releaseStimuli;
- (void)reset;
- (void)showOffsets;
- (void)startStimuli;
- (void)stopAllStimuli;
- (void)tallyStimuli;

@end
