//
// TwoOpto.h
// TwoOpto
//
// Copyright 2006-2026 All rights reserved.
//

#import "TO.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>
#import "TOStateSystem.h"

@interface TwoOpto:LLTaskPlugIn {

    NSWindowController      *behaviorController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;

    IBOutlet NSTextField    *maxPowerOpto0Text;
    IBOutlet NSTextField    *maxPowerOpto1Text;
    IBOutlet NSMenuItem     *probeMenuItem;
    IBOutlet NSWindow       *stimulusDialog;
}

@property (readonly) BlockStatus blockStatus;
@property (readonly, strong) LLDigitalOut *digitalOut;
@property (assign) id nidaqTask;
@property (strong) NSArray *observerKeyArray;
@property (strong) TOStimuli *stimuli;
@property IBOutlet NSTableView *stimTable;
@property TrialDesc trial;
@property (assign) long trialCounter;

- (void)countTrial:(long)certificate;
- (IBAction)doGaborSettings:(id)sender;
- (IBAction)doSettings:(id)sender;
- (void)resetBlockStatus;
- (BOOL)selectTrial;
- (void)tableViewTypeStrings;
- (void)updateBlockStatus;

@end
