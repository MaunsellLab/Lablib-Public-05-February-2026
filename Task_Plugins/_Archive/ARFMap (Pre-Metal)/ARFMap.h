//
//  ARFMap.h
//  ARFMap
//
//  Created by John Maunsell on 12/23/04.
//  Copyright 2004-2020 All rights reserved.
//

#import "ARF.h"
#import "ARFStateSystem.h"
#import "ARFEyeXYController.h"
#import "ARFDigitalOut.h"
#import "ARFMatlabController.h"

@interface ARFMap : LLTaskPlugIn {

    NSMenuItem              *actionsMenuItem;
    NSPoint                 currentEyesUnits[kEyes];
    ARFEyeXYController      *eyeXYController;                // Eye position display
    NSMenuItem              *settingsMenuItem;
    NSWindowController      *summaryController;
    NSWindowController      *xtController;
    NSArray                 *topLevelObjects;
    ARFMatlabController     *matlabController;
    
    IBOutlet NSMenu            *settingsMenu;
    IBOutlet NSMenu            *actionsMenu;
}

@property (readonly, strong) ARFStimuli *stimuli;

- (void)dataCollect:(NSTimer *)timer;
- (IBAction)doFixSettings:(id)sender;
- (IBAction)doJuice:(id)sender;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;

@end
