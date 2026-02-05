//
//  ChangeProbability.h
//  ChangeProbability
//
//  Copyright 2012. All rights reserved.
//

#import "CP.h"
#import "CPStateSystem.h"
#import "CPEyeXYController.h"
#import "CPDigitalOut.h"

@interface ChangeProbability:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
    NSWindowController 		*behaviorController;
	LLControlPanel			*controlPanel;
	NSPoint					currentEyesUnits[kEyes];
    CPEyeXYController		*eyeXYController;				// Eye position display
	NSMenuItem				*settingsMenuItem;
//    NSWindowController 		*spikeController;
    NSWindowController 		*summaryController;
	LLTaskStatus			*taskStatus;
    NSArray                 *topLevelObjects;
    NSWindowController 		*xtController;

    IBOutlet NSMenu			*actionsMenu;
    IBOutlet NSMenu			*settingsMenu;
	IBOutlet NSTextField	*rewardAverageField;
	IBOutlet NSTextField	*rewardTrialField;
	IBOutlet NSMenuItem		*runStopMenuItem;
}

- (IBAction)doCueSettings:(id)sender;
- (IBAction)doFixSettings:(id)sender;
- (IBAction)doStimSettings:(id)sender;
- (IBAction)doTargetSettings:(id)sender;
- (IBAction)doJuice:(id)sender;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (void)doRewardAverage:(NSString *)averageString;
- (void)doRewardTrial:(NSString *)trialString;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (CPStimuli *)stimuli;
- (void)updateChangeOriTable;

@end
