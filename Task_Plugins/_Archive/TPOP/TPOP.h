//
//  TPOP.h
//  TPOP
//
//  Copyright 2006-2020 All rights reserved.
//

#import "TP.h"
#import "TPMatlabController.h"
#import "TPStateSystem.h"

@interface TPOP:LLTaskPlugIn {

    NSMenuItem              *actionsMenuItem;
    NSWindowController      *behaviorController;
    TPMatlabController      *matlabController;
    NSMenuItem              *settingsMenuItem;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
    NSWindowController      *xtController;

    IBOutlet NSMenu         *actionsMenu;
    IBOutlet NSTextField    *maxPower1PText;
    IBOutlet NSTextField    *maxPower2PText;
    IBOutlet NSWindow       *preferencesDialog;
    IBOutlet NSMenuItem     *probeMenuItem;
//    IBOutlet NSMenuItem     *runStopMenuItem;
    IBOutlet NSMenu         *settingsMenu;
    IBOutlet NSWindow       *stimulusDialog;
}

- (BOOL)clipPower:(float)maxPower forChannel:(long)channel;
- (IBAction)doGaborSettings:(id)sender;
- (IBAction)doJuice:(id)sender;
- (void)doPreferences;
- (IBAction)doReset:(id)sender;
- (IBAction)doSettings:(id)sender;

@property (strong) NSArray *observerKeyArray;
@property (readonly, strong) TPStimuli *stimuli;

@end
