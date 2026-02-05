/*
IDStimuli.h
*/

#import "ID.h"

@interface IDStimuli : NSObject <LLVisualStimOwner> {

	DisplayParam			display;
    TrialDesc               trial;
}

- (void)doGaborSettings;
- (void)presentStimulus:(TrialDesc *)pTrial;
- (void)stopAllStimuli;
- (void)unbindGabor;

@property BOOL abortStimuli;
@property (retain) LLGabor *backGabor;
@property (retain) LLIntervalMonitor *monitor;
@property (retain) LLPulseProfile *pulseProfile;
@property (retain) LLPulseProfile *rampProfile;
@property long trialStartFrame;
@property BOOL stimulusActive;                          // stimulus has been set up (but might not yet be visible)
@property long stimFrame;
@property BOOL stimulusOn;                              // stimulus is currently visible on the display

@end
