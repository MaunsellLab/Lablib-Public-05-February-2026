//
//  OrientationChange.h
//  OrientationChange
//
//  Copyright 2006. All rights reserved.
//

#import "OC.h"
#import "OCStateSystem.h"
#import "OCEyeXYController.h"
#import "OCDigitalOut.h"

@interface OrientationChange:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
    NSWindowController 		*behaviorOriController;
    NSWindowController 		*behaviorSFController;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyeUnits;
    OCEyeXYController		*eyeXYController;				// eye position display
	NSMenuItem				*settingsMenuItem;
    NSWindowController 		*summaryController;
	LLTaskStatus			*taskStatus;
    NSArray                 *topLevelObjects;
    NSWindowController 		*xtController;

    IBOutlet NSMenu			*actionsMenu;
    IBOutlet NSMenu			*settingsMenu;
	IBOutlet NSTextField	*rewardAverageText;
	IBOutlet NSMenuItem		*runStopMenuItem;
}
    
- (IBAction)doCueSettings:(id)sender;
- (IBAction)doFixSettings:(id)sender;
- (IBAction)doJuice:(id)sender;

- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (void)doRewardAverage:(NSString *)theString;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (IBAction)doStimSettings:(id)sender;
- (OCStimuli2 *)stimuli;
- (void)updateChangeDirTable;
- (void)updateChangeSFTable;

@end
