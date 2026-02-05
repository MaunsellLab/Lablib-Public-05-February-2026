//
//  MicrostimStaircase.h
//  MicrostimStaircase
//
//  Created by John Maunsell on January 21, 2005
//  Copyright 2005. All rights reserved.
//

#import "MSS.h"
#import "MSSStateSystem.h"
#import "MSSEyeXYController.h"

@interface MicrostimStaircase:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
    NSWindowController 		*behaviorController;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyeUnits;
    MSSEyeXYController		*eyeXYController;				// Eye position display
	NSMenuItem				*settingsMenuItem;
    NSWindowController 		*summaryController;
    NSWindowController 		*xtController;
    IBOutlet NSMenu			*settingsMenu;
    IBOutlet NSMenu			*actionsMenu;
	IBOutlet NSMenuItem		*runStopMenuItem;
    NSArray                 *topLevelObjects;
}

- (IBAction)doJuice:(id)sender;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (MSSStimuli *)stimuli;

@end
