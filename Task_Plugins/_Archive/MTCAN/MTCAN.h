//
//  MTCAN.h
//  MTCAN
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTC.h"
#import "MTCStateSystem.h"
#import "MTCDiagnosticsController.h"
#import "MTCEyeXYController.h"
#import "MTCStateSystem.h"
#import "Quest.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>

@interface MTCAN:LLTaskPlugIn {

    NSWindowController      *behaviorController;
    NSPoint                 currentEyesUnits[kEyes];
    MTCEyeXYController      *eyeXYController;                // Eye position display
    NSWindowController      *spikeController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
}

@property BlockStatus blockStatus;
@property (readonly, strong) MTCDiagnosticsController *diagnosticsController;
@property (readonly, strong) LLDigitalOut *digitalOut;
@property (strong, readonly) NSArray *respWindows;
@property BlockStatus *pBS;
@property Quest *q;
@property (strong) MTCStimuli *stimuli;
@property TrialDesc trial;
@property long trialCounter;

- (IBAction)doFixSettings:(id)sender;
- (IBAction)doTaskGaborSettings:(id)sender;

@end

