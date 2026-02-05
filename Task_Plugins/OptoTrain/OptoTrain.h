//
// OptoTrain.h
// OptoTrain
//
// Copyright 2006-2026 All rights reserved.
//

#import "OT.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>
#import "OTStateSystem.h"

@interface OptoTrain:LLTaskPlugIn {

}

@property (assign) BOOL AODone;
@property (readonly, strong) LLDigitalOut *digitalOut;
@property (strong) OTStimuli *stimuli;
@property (assign) long trialCounter;
@property (assign) BlockStatus *pBS;
@property (assign) TrialDesc *pT;
@property (assign) BOOL resetNeeded;

- (IBAction)doGaborSettings:(id)sender;
- (IBAction)doSettings:(id)sender;
- (void)timeAOScan:(long)delayMS;

@end
