/*
SQStimuli.h
*/

#import "SQ.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLIntervalMonitor.h>

@interface SQStimuli : NSObject <LLVisualStimOwner> {

    DisplayParam    display;
    long            durationMS;
    short           selectTable[kMaxStimuli];
    TrialDesc       trial;
}

@property BOOL abortStimuli;
@property (retain) LLGabor *gabor;
@property (retain) LLIntervalMonitor *monitor;
@property float originalContrast;
@property long stimFrame;
@property BOOL stimSequenceUnderway;
@property BOOL stimulusOn;

- (void)doGaborSettings;
- (void)startStimulus:(TrialDesc *)pTrial;
- (void)stopAllStimuli;
- (void)unbindGabor;

@end
