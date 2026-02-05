//
//  SignalDetection2.h
//  SignalDetection2
//
//  Copyright 2006. All rights reserved.
//

#import "SDT.h"
#import "SDTStateSystem.h"
#import "SDTEyeXYController.h"
//#import "SDTRoundToStimCycle.h"
#import "SDTDigitalOut.h"

long    argRand;
BOOL    resetFlag;


@interface SignalDetection2:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyesUnits[kEyes];
    SDTEyeXYController		*eyeXYController;				// Eye position display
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

//- (SDTDigitalOut *)digitalOut;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (SDTStimuli *)stimuli;
- (void)updateChangeTable;

@end
