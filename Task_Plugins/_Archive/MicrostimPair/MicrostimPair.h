//
//  MicrostimPair.h
//  MicrostimPair
//
//  Created by John Maunsell on January 21, 2005
//  Copyright 2005. All rights reserved.
//

#import "MSP.h"
#import "MSPStateSystem.h"
#import "MSPEyeXYController.h"

@interface MicrostimPair:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
    NSWindowController 		*behaviorController;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyeUnits;
	float					currentLimitUA;
    MSPEyeXYController		*eyeXYController;				// Eye position display
	NSMenuItem				*settingsMenuItem;
    NSWindowController 		*summaryController;
    NSWindowController 		*xtController;
	LLTaskStatus			*taskStatus;
    LLFilterExp				*xFilter;
	LLFilterExp				*yFilter;
	
	IBOutlet NSMenu			*settingsMenu;
    IBOutlet NSMenu			*actionsMenu;
	IBOutlet NSMenuItem		*runStopMenuItem;
}

- (void)checkCurrentLimits:(BOOL)alwaysAlertUser;
- (float)currentLimitUA;
- (IBAction)doJuice:(id)sender;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (void)setCurrentLimitUA:(float)newLimit;
- (MSPStimuli *)stimuli;

@end
