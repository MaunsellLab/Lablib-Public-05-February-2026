//
//  IncDec.h
//  IncDec
//
//  Copyright 2006-2021. All rights reserved.
//

#import "IDMatlabController.h"
#import "IDStateSystem.h"

@interface IncDec:LLTaskPlugIn {

    NSWindowController          *behaviorController;
    NSWindowController          *summaryController;
    NSArray                     *topLevelObjects;

    IBOutlet NSTextFieldCell    *maxOpticalPowerText;
    IBOutlet NSTextFieldCell    *maxVisualPowerText;
    IBOutlet NSWindow           *stimulusDialog;
}

@property (readonly, strong) LLDigitalOut *digitalOut;
@property (retain) IDMatlabController *matlabController;
@property (retain) NSArray *observerKeyArray;
@property (retain) NSArray *observerStimKeyArray;
@property (retain) IDStimuli *stimuli;

- (IBAction)doGaborSettings:(id)sender;
- (IBAction)doJuice:(id)sender;
- (IBAction)doReset:(id)sender;
- (IBAction)doSettings:(id)sender;

@end

