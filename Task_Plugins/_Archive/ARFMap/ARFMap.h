//
// ARFMap.h
// ARFMap
//
// Copyright 2004-2025. All rights reserved.
//

#import "ARF.h"
#import "ARFStateSystem.h"
#import "ARFDigitalOut.h"
#import "ARFMatlabController.h"

@interface ARFMap : LLTaskPlugIn {

    NSMenuItem                *actionsMenuItem;
    NSPoint                   currentEyesUnits[kEyes];
    NSMenuItem                *settingsMenuItem;
    NSWindowController        *summaryController;
    NSWindowController        *xtController;
    NSArray                  *topLevelObjects;
    ARFMatlabController      *matlabController;
    
    IBOutlet NSMenu            *settingsMenu;
    IBOutlet NSMenu            *actionsMenu;
    IBOutlet NSTextField       *maxLaserText;
}

@property (retain) LLLaserCalibrator *laserCalibrator;
@property (NS_NONATOMIC_IOSONLY, readonly, strong) ARFStimuli *stimuli;

- (void)dataCollect:(NSTimer *)timer;
- (IBAction)doFixSettings:(id)sender;
- (IBAction)doJuice:(id)sender;
- (IBAction)doLaserCalibrator:(id)sender;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;

@end
