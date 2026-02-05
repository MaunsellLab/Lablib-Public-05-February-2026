//
//  MemorySaccade.h
//  MemorySaccade
//
//  Copyright 2006-2020 All rights reserved.
//

#import "MS.h"
#import "MSStateSystem.h"
#import "MSEyeXYController.h"
#import "MSDigitalOut.h"
#import "MSMatlabController.h"

@interface MemorySaccade:LLTaskPlugIn {

    NSMenuItem          *actionsMenuItem;
    NSPoint             currentEyesUnits[kEyes];
    MSEyeXYController   *eyeXYController;                // Eye position display
    NSMenuItem          *settingsMenuItem;
    NSWindowController  *signalController;
    NSWindowController  *spikeController;
    NSWindowController  *summaryController;
    MSMatlabController  *matlabController;
    NSArray             *topLevelObjects;
    NSWindowController  *xtController;
    NSMutableArray      *positionArray;

    IBOutlet NSMenu     *actionsMenu;
    IBOutlet NSMenu     *settingsMenu;
}

- (IBAction)doFixSettings:(id)sender;
- (IBAction)doGoalSettings:(id)sender;
- (IBAction)doJuice:(id)sender;

- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
@property (strong) NSArray *observerKeyArray;
@property (strong) MSStimuli *stimuli;

@end
