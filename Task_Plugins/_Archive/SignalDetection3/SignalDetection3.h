//
//  SignalDetection3.h
//  SignalDetection3
//
//  Copyright 2006. All rights reserved.
//

#import "SDR.h"
#import "SDRStateSystem.h"
#import "SDREyeXYController.h"
//#import "SDRRoundToStimCycle.h"
#import "SDRDigitalOut.h"

@interface SignalDetection3:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyesUnits[kEyes];
    SDREyeXYController		*eyeXYController;				// Eye position display
	NSMenuItem				*settingsMenuItem;
    NSWindowController 		*signalController;
    NSWindowController 		*spikeController;
    NSWindowController 		*summaryController;
	//LLTaskStatus			*taskStatus;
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

//- (SDRDigitalOut *)digitalOut;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (SDRStimuli *)stimuli;
- (void)updateChangeTable;

@end
