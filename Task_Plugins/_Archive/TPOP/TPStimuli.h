/*
TPStimuli.h
*/

#import "TP.h"

@interface TPStimuli : NSObject <LLVisualStimOwner> {

    DisplayParam            display;
    long                    durationMS;
    LLIntervalMonitor       *monitor;
    short                   selectTable[kMaxStimuli];
    TrialDesc               trial;
}

- (void)doGaborSettings;
- (void)startStimulus:(TrialDesc *)pTrial;
- (void)stopAllStimuli;
- (void)unbindGabor;

@property BOOL abortStimuli;
@property (retain) LLGabor *gabor;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property float originalContrast;
@property float stimFrame;
@property BOOL stimSequenceUnderway;
@property BOOL stimulusOn;

@end
