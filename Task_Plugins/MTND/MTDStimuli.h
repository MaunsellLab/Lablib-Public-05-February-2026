/*
MTDStimuli.h
*/

#import "MTD.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLIntervalMonitor.h>

#define kMTDGaborSigmaDegKey    @"MTDGaborSigmaDeg"

@interface MTDStimuli : NSObject  <LLVisualStimOwner> {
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

- (void)displayTarget;
- (void)doRFStep:(BOOL)stepCW;
- (void)fixSpotOn;
- (void)makeStimLists;
- (void)releaseStimuli;
- (void)reset;
- (void)setGaborSpatialSettings;
- (void)showOffsets;
- (void)startStimuli;
- (void)stopAllStimuli;
- (void)tallyStimuli;

@end
