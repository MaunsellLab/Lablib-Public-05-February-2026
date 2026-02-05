/*
OTStimuli.h
*/

#import "OT.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLIntervalMonitor.h>
#import <Lablib/LLDataDevice.h>

@interface OTStimuli : NSObject <LLVisualStimOwner> {

    DisplayParam    display;
    long            durationMS;
    short           selectTable[kMaxStimuli];
    TrialDesc       trial;
}

@property BOOL abortStimuli;
@property (retain) LLGabor *gabor;
@property (retain, readonly) LLIntervalMonitor *monitor;
@property (retain, readonly) LLOptoTrain *optoTrain;
@property float originalContrast;
@property long stimFrame;
@property BOOL stimSequenceUnderway;
@property BOOL stimulusOn;

- (void)doGaborSettings;
- (void)doOptoTrainParameters;
- (BOOL)setDiodeGate:(GateVoltage)diodeState leverGate:(GateVoltage)leverState;
- (void)startStimulus:(TrialDesc *)pTrial;
- (void)stopAllStimuli;
- (OptoTrainData *)trainData;
- (long)trainDurMS;
- (void)unbindGabor;

@end
