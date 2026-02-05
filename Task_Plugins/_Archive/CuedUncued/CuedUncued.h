//
//  CuedUncued.h
//  CuedUncued
//
//  Copyright 2006. All rights reserved.
//

#import "CU.h"
#import "CUStateSystem.h"
#import "CUEyeXYController.h"
#import "CUDigitalOut.h"

@interface CuedUncued:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
    NSWindowController 		*behaviorOriController;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyeUnits;
    CUEyeXYController		*eyeXYController;				// eye position display
	NSMenuItem				*settingsMenuItem;
    NSWindowController 		*summaryController;
	LLTaskStatus			*taskStatus;
    NSWindowController 		*xtController;

    IBOutlet NSMenu			*actionsMenu;
    IBOutlet NSMenu			*settingsMenu;
	IBOutlet NSTextField	*rewardAverageText;
	IBOutlet NSMenuItem		*runStopMenuItem;
}
    
- (IBAction)doCueSettings:(id)sender;
- (IBAction)doFixSettings:(id)sender;
- (IBAction)doJuice:(id)sender;

//- (CUDigitalOut *)digitalOut;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (void)doRewardAverage:(NSString *)theString;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (IBAction)doStimSettings:(id)sender;
- (CUStimuli *)stimuli;
- (void)updateChangeDirTable;
- (void)updateChangeSFTable;

@end
