//
//  OKPower.h
//  OKPower
//
//  Copyright 2006-2024 All rights reserved.
//

#import "OKPStateSystem.h"
#import "OKPStimuli.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>

@interface OKPower:LLTaskPlugIn {

    NSWindowController          *behaviorController;
    NSWindowController          *summaryController;
    NSArray                     *topLevelObjects;

    IBOutlet NSTextFieldCell    *maxOpticalPowerText;
    IBOutlet NSTextFieldCell    *maxVisualPowerText;
    IBOutlet NSTableView        *repTable;
    IBOutlet NSWindow           *stimulusDialog;
}

@property (readonly, strong) LLDigitalOut *digitalOut;
@property (strong) NSArray *observerKeyArray;
@property (assign) BOOL resetFlag;
@property (strong) OKPStimuli *stimuli;
@property (assign) long trialCounter;

- (IBAction)doGaborSettings:(id)sender;
- (IBAction)doSettings:(id)sender;

@end

