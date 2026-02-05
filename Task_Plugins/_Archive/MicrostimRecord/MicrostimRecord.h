//
//  MicrostimRecord.h
//  MicrostimRecord
//
//  Copyright 2006. All rights reserved.
//

#import "MR.h"
#import "MRStateSystem.h"
#import "MREyeXYController.h"
#import "MRRoundToStimCycle.h"
#import "MRDigitalOut.h"

@interface MicrostimRecord:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyeUnits;
    MREyeXYController		*eyeXYController;				// Eye position display
	NSMenuItem				*settingsMenuItem;
    NSWindowController 		*summaryController;
	LLTaskStatus			*taskStatus;
    NSWindowController 		*xtController;

    IBOutlet NSMenu			*actionsMenu;
    IBOutlet NSMenu			*settingsMenu;
	IBOutlet NSMenuItem		*runStopMenuItem;
}

- (IBAction)doGabor0Settings:(id)sender;
- (IBAction)doGabor1Settings:(id)sender;
- (IBAction)doFixSettings:(id)sender;
- (IBAction)doJuice:(id)sender;

- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (MRStimuli *)stimuli;

@end
