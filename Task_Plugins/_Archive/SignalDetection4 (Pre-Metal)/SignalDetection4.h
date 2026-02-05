//
//  SignalDetection4.h
//  SignalDetection4
//
//  Copyright 2006-2020 All rights reserved.
//

#import "SDS.h"
#import "SDSStateSystem.h"
#import "SDSEyeXYController.h"

@interface SignalDetection4:LLTaskPlugIn {

    NSMenuItem              *actionsMenuItem;
    NSPoint                 currentEyesUnits[kEyes];
    SDSEyeXYController      *eyeXYController;                // Eye position display
    NSMenuItem              *settingsMenuItem;
    NSWindowController      *signalController;
    NSWindowController      *spikeController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
    NSWindowController      *xtController;

    IBOutlet NSMenu         *actionsMenu;
    IBOutlet NSTextField    *maxLaserText;
    IBOutlet NSMenu         *settingsMenu;
//    IBOutlet NSMenuItem     *runStopMenuItem;
}

@property (retain) NSArray *observerKeyArray;
@property (retain) LLLaserCalibrator *laserCalibrator;
@property (strong) SDSStimuli *stimuli;

- (IBAction)doGabor0Settings:(id)sender;
- (IBAction)doGabor1Settings:(id)sender;
- (IBAction)doFixSettings:(id)sender;
- (IBAction)doJuice:(id)sender;
- (IBAction)doLaserCalibrator:(id)sender;
- (IBAction)doTargetSettings:(id)sender;
- (IBAction)doNonTargetSettings:(id)sender;
- (IBAction)doCueSettings:(id)sender; //Temporary: SG

- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (void)updateChangeTable;

@end
