//
// Staircase.h
// Staircase
//
// Copyright 2018-2026 All rights reserved.
//

#import "STC.h"
#import "Quest.h"
#import "STCStateSystem.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>

@interface Staircase:LLTaskPlugIn {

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
@property Quest *q;
@property (retain) STCStimuli *stimuli;
@property long trialCounter;

- (IBAction)doGaborSettings:(id)sender;
- (IBAction)doSettings:(id)sender;

@end
