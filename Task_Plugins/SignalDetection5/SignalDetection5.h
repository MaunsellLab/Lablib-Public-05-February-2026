//
// SignalDetection5.h
// SignalDetection5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDT.h"
#import "SDTStateSystem.h"
#import "SDTMatlabController.h"
#import <Lablib/LLEyeXYController.h>
#import <Lablib/LLTaskPlugIn.h>

@interface SignalDetection5:LLTaskPlugIn {

    NSPoint                 currentEyesUnits[kEyes];
    LLEyeXYController       *eyeXYController;                // Eye position display
    NSMenuItem              *settingsMenuItem;
    NSWindowController      *signalController;
    NSWindowController      *spikeController;
    NSWindowController      *summaryController;
    SDTMatlabController     *matlabController;
    NSArray                 *topLevelObjects;
    NSWindowController      *xtController;

    IBOutlet NSTextField    *maxLaserText;
}

@property (readonly, strong) LLDigitalOut *digitalOut;
@property (strong) SDTStimuli *stimuli;

- (IBAction)doGabor0Settings:(id)sender;
- (IBAction)doGabor1Settings:(id)sender;
- (IBAction)doFixSettings:(id)sender;
- (IBAction)doJuice:(id)sender;
- (IBAction)doLaserCalibrator:(id)sender;
- (IBAction)doTargetSettings:(id)sender;
- (IBAction)doNonTargetSettings:(id)sender;
- (IBAction)doCueSettings:(id)sender;
- (IBAction)doReset:(id)sender;
- (void)updateChangeTable;

@end
