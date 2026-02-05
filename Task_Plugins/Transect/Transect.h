//
// Transect.h
// Transect
//
// Copyright 2006-2026 All rights reserved.
//

#import "TR.h"
#import "TRStimuli.h"
#import "TRStateSystem.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>

@interface Transect:LLTaskPlugIn {

    NSWindowController      *behaviorController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;

    IBOutlet NSTextField    *maxPowerOptiText;
    IBOutlet NSTextField    *maxPowerQuenchText;
    IBOutlet NSMenuItem     *probeMenuItem;
    IBOutlet NSWindow       *stimulusDialog;
}

@property (readonly, strong) LLDigitalOut *digitalOut;
@property (assign) id nidaqTask;
@property (strong) NSArray *observerKeyArray;
@property BOOL resetFlag;
@property (strong) TRStimuli *stimuli;
@property (assign) long trialCounter;

- (IBAction)doGaborSettings:(id)sender;
- (IBAction)doSettings:(id)sender;

@end
