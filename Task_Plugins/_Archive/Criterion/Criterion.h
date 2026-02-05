//
//  Criterion.h
//  Criterion
//
//  Copyright 2006. All rights reserved.
//

#import "CR.h"
#import "CRStateSystem.h"
#import "CREyeXYController.h"
#import "CRRoundToStimCycle.h"
#import "CRDigitalOut.h"

@interface Criterion:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
    NSWindowController 		*behaviorController;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyesUnits[kEyes];
    CREyeXYController		*eyeXYController;				// Eye position display
	NSMenuItem				*settingsMenuItem;
    NSWindowController 		*signalController;
    NSWindowController 		*spikeController;
    NSWindowController 		*summaryController;
	LLTaskStatus			*taskStatus;
    NSArray                 *topLevelObjects;
    NSWindowController 		*xtController;

    IBOutlet NSMenu			*actionsMenu;
    IBOutlet NSMenu			*settingsMenu;
	IBOutlet NSMenuItem		*runStopMenuItem;
}

- (IBAction)doGabor0Settings:(id)sender;
- (IBAction)doGabor1Settings:(id)sender;
- (IBAction)doFixSettings:(id)sender;
- (IBAction)doJuice:(id)sender;

//- (CRDigitalOut *)digitalOut;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (CRStimuli *)stimuli;
- (void)updateChangeTable;

@end
