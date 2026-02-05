/*
MTCStimuli.h
*/

#import "MTC.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLIntervalMonitor.h>

@interface MTCStimuli : NSObject  <LLVisualStimOwner> {
    @private
    long                interstimFrames[kRFStimTypes * kRFStimTypes];
    short               selectTable[kStimPerLocation];
}

@property BOOL abortStimuli;
@property long firstFrame;
@property (readonly, strong) LLFixTarget *fixSpot;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property long stimFrame;
@property (strong) NSMutableArray   *stimList;
@property BOOL stimSequenceUnderway;
@property BOOL stimulusOn;
@property BOOL targetOn;
@property long targetOnFrame;
@property (strong, readonly) NSMutableArray *taskGabors;
@property double trialStartTimeS;

- (void)displayTarget;
- (void)fixSpotOn;
- (void)makeStimList;
- (void)releaseStimuli;
- (void)shuffleStimListFrom:(short)start count:(short)count;
- (void)shuffleStimSequence;
- (void)startStimuli;
- (void)stopAllStimuli;
- (void)tallyStimuli;

@end
