//
//  TOJ.h
//  Microstim
//
//  Created by John Maunsell on January 21, 2005
//  Copyright 2005. All rights reserved.
//  Mehdi modified on April 28 2008.

#import "MS.h"
#import "MSStateSystem.h"
#import "MSEyeXYController.h"

@interface TOJ:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
    NSWindowController 		*behaviorController;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyeUnits;
    MSEyeXYController		*eyeXYController;				// Eye position display
	NSMenuItem				*settingsMenuItem;
    NSWindowController 		*summaryController;
    NSWindowController 		*xtController;
	LLTaskStatus			*taskStatus;
    IBOutlet NSMenu			*settingsMenu;
    IBOutlet NSMenu			*actionsMenu;
	IBOutlet NSMenuItem		*runStopMenuItem;
}

- (IBAction)doJuice:(id)sender;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (MSStimuli *)stimuli;
- (void)updateStimArray;
- (void)updateStimValues;
+ (Parameters)params;
@end
