//
//  OptiPulse2.h
//  OptiPulse2
//
//  Copyright 2006-2020 All rights reserved.
//

#import "OPAMatlabController.h"
#import "OPAStateSystem.h"
#import "OPAStimuli.h"

@interface OptiPulse2:LLTaskPlugIn {

    NSMenuItem                  *actionsMenuItem;
    NSWindowController          *behaviorController;
    NSMenuItem                  *settingsMenuItem;
    NSWindowController          *summaryController;
    NSArray                     *topLevelObjects;

    IBOutlet NSMenu             *actionsMenu;
    IBOutlet NSTableColumn      *delay0Column;
    IBOutlet NSTableColumn      *delay1Column;
    IBOutlet NSTextFieldCell    *maxOpticalPowerText;
    IBOutlet NSTextFieldCell    *maxVisualPowerText;
    IBOutlet NSMenu             *settingsMenu;
    IBOutlet NSTabView          *visualStimTabView;
    IBOutlet NSWindow           *stimulusDialog;
}

@property (readonly, strong) LLDigitalOut *digitalOut;
@property (assign) long keyCode;
@property (assign) id nidaqTask;
@property (strong) NSArray *observerKeyArray;
@property (strong) OPAMatlabController *matlabController;
@property (assign) BOOL resetFlag;
@property (strong) OPAStimuli *stimuli;
@property (assign) double stimulusOnTimeS;
@property (assign) long trialCounter;

- (IBAction)doGaborSettings:(id)sender;
- (IBAction)doJuice:(id)sender;
- (IBAction)doReset:(id)sender;
- (IBAction)doRewardSettings:(id)sender;
- (IBAction)doSettings:(id)sender;

@end

