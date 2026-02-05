//
//  DCTUNPlugin.h
//  DCTuning
//
//  Copyright 2006. All rights reserved.
//

#import "DCTUN.h"
#import "DCTUNStateSystem.h"
#import "DCTUNEyeXYController.h"
#import "DCTUNDigitalOut.h"

@interface DCTUNPlugin:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyeUnits;
    DCTUNEyeXYController		*eyeXYController;				// Eye position display
	NSMenuItem				*settingsMenuItem;
    NSWindowController 		*spikeController;
    NSWindowController 		*summaryController;
	LLTaskStatus			*taskStatus;
    NSWindowController 		*xtController;

    IBOutlet NSMenu				*actionsMenu;
 	IBOutlet NSMenuItem			*runStopMenuItem;
	IBOutlet NSMenu				*settingsMenu;
	IBOutlet NSArrayController	*stimController;
	IBOutlet NSArrayController	*testController;
	IBOutlet NSTextField		*valuesString;
}

- (IBAction)do360DegTest:(id)sender;
- (IBAction)doCueSettings:(id)sender;
- (IBAction)doFixSettings:(id)sender;
- (IBAction)doJuice:(id)sender;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (IBAction)doStimSettings:(id)sender;
- (void)loadTestParams;
- (DCTUNStimuli *)stimuli;
- (NSString *)valuesString;


@end
