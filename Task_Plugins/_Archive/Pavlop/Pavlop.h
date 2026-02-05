//
// Pavlop.h
// Pavlop
//
// Copyright 2006-2025 All rights reserved.
//

#import "PO.h"
#import "POStateSystem.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>

@interface Pavlop:LLTaskPlugIn {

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
@property (assign) BOOL resetFlag;
@property (strong) POStimuli *stimuli;
@property (assign) long trialCounter;
@property (assign) long waitingForQuench;

- (IBAction)doGaborSettings:(id)sender;
- (IBAction)doSettings:(id)sender;

@end
