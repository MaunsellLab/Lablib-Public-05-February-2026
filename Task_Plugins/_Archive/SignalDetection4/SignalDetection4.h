//
//  SignalDetection4.h
//  SignalDetection4
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDS.h"
#import "SDSStateSystem.h"
#import "SDSEyeXYController.h"
#import "SDSMatlabController.h"

@interface SignalDetection4:LLTaskPlugIn {

    NSMenuItem              *actionsMenuItem;
    NSPoint                 currentEyesUnits[kEyes];
    SDSEyeXYController      *eyeXYController;                // Eye position display
    NSMenuItem              *settingsMenuItem;
    NSWindowController      *signalController;
    NSWindowController      *spikeController;
    NSWindowController      *summaryController;
    SDSMatlabController      *matlabController;
    NSArray                 *topLevelObjects;
    NSWindowController      *xtController;

    IBOutlet NSMenu         *actionsMenu;
    IBOutlet NSTextField    *maxLaserText;
    IBOutlet NSMenu         *settingsMenu;
}

@property (NS_NONATOMIC_IOSONLY, retain) LLLaserCalibrator *laserCalibrator;
@property (NS_NONATOMIC_IOSONLY, strong) SDSStimuli *stimuli;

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
- (IBAction)doRFMap:(id)sender;
- (void)updateChangeTable;

@end
