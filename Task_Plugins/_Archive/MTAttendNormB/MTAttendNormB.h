//
//  MTAttendNormB.h
//  MTAttendNormB
//
//  Copyright 2006. All rights reserved.
//

#import "MTANB.h"
#import "MTANBStateSystem.h"
#import "MTANBEyeXYController.h"
#import "MTANBDigitalOut.h"

@interface MTAttendNormB:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
    NSWindowController 		*behaviorController;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyeUnits;
    MTANBEyeXYController		*eyeXYController;				// Eye position display
	NSMenuItem				*settingsMenuItem;
    NSWindowController 		*spikeController;
    NSWindowController 		*summaryController;
	LLTaskStatus			*taskStatus;
    NSWindowController 		*xtController;

    IBOutlet NSMenu			*actionsMenu;
    IBOutlet NSMenu			*settingsMenu;
	IBOutlet NSTextField	*rewardAverageField;
	IBOutlet NSMenuItem		*runStopMenuItem;
}

- (IBAction)doCueSettings:(id)sender;
- (IBAction)doGaborSettings:(id)sender;
- (IBAction)doFixSettings:(id)sender;
- (IBAction)doJuice:(id)sender;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (void)doRewardAverage:(NSString *)theString;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (MTANBStimuli *)stimuli;

@end
