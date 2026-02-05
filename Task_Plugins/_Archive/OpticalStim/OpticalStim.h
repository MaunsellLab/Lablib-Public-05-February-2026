//
//  OpticalStim.h
//  OpticalStim
//
//  Created by John Maunsell on January 21, 2005
//  Copyright 2005. All rights reserved.
//

#import "OS.h"
#import "OSStateSystem.h"
#import "OSEyeXYController.h"

@interface OpticalStim:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
    NSWindowController 		*behaviorController;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyeUnits;
    OSEyeXYController		*eyeXYController;				// Eye position display
	LLLaserCalibrator		*laserCalibrator;
	NSMenuItem				*settingsMenuItem;
    NSWindowController 		*summaryController;
    NSWindowController 		*xtController;
    IBOutlet NSMenu			*actionsMenu;
    IBOutlet NSMenu			*settingsMenu;
	IBOutlet NSMenuItem		*runStopMenuItem;
	IBOutlet NSTextField	*maxMWTextField;
}

- (float)calibratedValueFor:(float)inputMW;
- (IBAction)doJuice:(id)sender;
- (void)doJuiceOff;
- (IBAction)doLaserCalibrator:(id)sender;
- (IBAction)doReset:(id)sender;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (OSStimuli *)stimuli;

@end
