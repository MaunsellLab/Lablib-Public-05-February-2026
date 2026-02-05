//
//  HumanAdaptation.h
//  HumanAdaptation
//
//  Created by John Maunsell on January 21, 2005
//  Copyright 2005. All rights reserved.
//

#import "HA.h"
#import "HAStateSystem.h"
#import "HADigitalOut.h"

@interface HumanAdaptation:LLTaskPlugIn {

	NSMenuItem				*actionsMenuItem;
    NSWindowController 		*behaviorController;
	LLControlPanel			*controlPanel;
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
- (IBAction)doTestImagesReset:(id)sender;
- (IBAction)doControlImagesReset:(id)sender;
- (IBAction)doTargetImagesReset:(id)sender;
- (IBAction)doReset:(id)sender;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (IBAction)doLoadControl:(id)sender;
- (IBAction)doLoadTest:(id)sender;
- (IBAction)doLoadTarget:(id)sender;
- (IBAction)doScrambleImages:(id)sender;
- (IBAction)doGrayscaleImages:(id)sender;
- (HAStimuli *)stimuli;

@end
