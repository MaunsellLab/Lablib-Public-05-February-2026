/*
MTNStimuli.h
*/

#import "MTN.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLIntervalMonitor.h>

#define kMTNGaborSigmaDegKey    @"MTNGaborSigmaDeg"

@interface MTNStimuli : NSObject  <LLVisualStimOwner> {
    @private
    short               selectTable[kStimPerLocation];
}

@property BOOL abortStimuli;
@property long firstFrame;
@property (readonly, strong) LLFixTarget *fixSpot;
@property (strong, readonly) NSMutableArray *gabors;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property long stimFrame;
@property BOOL stimSequenceUnderway;
@property BOOL stimulusOn;
@property BOOL targetOn;
@property long targetOnFrame;
@property double trialStartTimeS;

//- (void)displayGaborSeparation;
- (void)displayTarget;
- (void)fixSpotOn;
- (void)makeStimLists;
- (void)releaseStimuli;
- (void)shuffleStimSequence;
- (void)startStimuli;
- (void)stopAllStimuli;
- (void)tallyStimuli;

@end
