//
//  OptiPulse.h
//  OptiPulse
//
//  Copyright 2006-2020 All rights reserved.
//

#import "OPMatlabController.h"
#import "OPStateSystem.h"
#import "OPStimuli.h"

@interface OptiPulse:LLTaskPlugIn {

    NSMenuItem                  *actionsMenuItem;
//    BlockStatus                 myBlockStatus;
    NSWindowController          *behaviorController;
    NSMenuItem                  *settingsMenuItem;
    NSWindowController          *summaryController;
    NSArray                     *topLevelObjects;

    IBOutlet NSMenu             *actionsMenu;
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
@property (strong) OPMatlabController *matlabController;
@property (assign) BOOL resetFlag;
@property (strong) OPStimuli *stimuli;
@property (assign) double stimulusOnTimeS;
@property (assign) long trialCounter;

- (IBAction)doGaborSettings:(id)sender;
- (IBAction)doJuice:(id)sender;
- (IBAction)doReset:(id)sender;
- (IBAction)doRewardSettings:(id)sender;
- (IBAction)doSettings:(id)sender;

#ifndef    NoGlobals
extern OptiPulse    *task;
extern BlockStatus  blockStatus;
#endif /* NoGlobals */

@end

