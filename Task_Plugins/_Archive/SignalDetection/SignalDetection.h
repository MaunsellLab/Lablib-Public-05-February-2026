//
//  SignalDetection.h
//  SignalDetection
//
//  Copyright 2006. All rights reserved.
//

#import "SD.h"
#import "SDStateSystem.h"
#import "SDEyeXYController.h"
//#import "SDRoundToStimCycle.h"
#import "SDDigitalOut.h"

@interface SignalDetection:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyesUnits[kEyes];
    SDEyeXYController		*eyeXYController;				// Eye position display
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

//- (SDDigitalOut *)digitalOut;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (SDStimuli *)stimuli;
- (void)updateChangeTable;

@end
