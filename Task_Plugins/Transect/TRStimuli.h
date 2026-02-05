/*
TRStimuli.h
*/

#import "TR.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLIntervalMonitor.h>

@interface TRStimuli : NSObject <LLVisualStimOwner> {

}

@property BOOL abortStimuli;
@property (retain) LLGabor *gabor;
@property (retain) LLIntervalMonitor *monitor;
@property long stimFrame;
@property BOOL stimSequenceUnderway;
@property BOOL stimulusOn;

- (void)clearDoneTable;
- (void)doGaborSettings;
- (StimDesc)randomStimulus;
- (void)shutterOpen;
- (void)startStimulus:(TrialDesc *)pTrial;
- (StimDesc *)stimDescData;
- (void)stopAllStimuli;
- (void)tallyStimulus;
- (void)unbindGabor;
- (void)updateBlockStatus;

@end
