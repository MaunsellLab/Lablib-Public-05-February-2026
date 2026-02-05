/*
OPStimuli.h
*/

@interface OPStimuli : NSObject <LLVisualStimOwner> {

	DisplayParam			display;
    TrialDesc               trial;
}

- (void)startStimulus:(TrialDesc *)pTrial;
- (void)stopAllStimuli;
- (void)unbindGabor;

@property BOOL abortStimuli;
@property (strong) LLGabor *gabor;
@property (strong) LLIntervalMonitor *monitor;
@property float originalContrast;
@property BOOL photodiode;
@property (strong) LLGabor *rampGabor;
@property long stimFrame;
@property BOOL stimSequenceUnderway;
@property BOOL stimulusOn;

@end
