//
// OptoMap.h
// OptoMap
//
// Copyright 2006-2025 All rights reserved.
//

#import "OM.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>
#import "OMStateSystem.h"
#import "OMStimTable.h"

@interface OptoMap:LLTaskPlugIn {

    NSWindowController      *behaviorController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;

    IBOutlet NSTextField    *maxPowerOptoText;
    IBOutlet NSTextField    *maxPowerQuenchText;
    IBOutlet NSMenuItem     *probeMenuItem;
    IBOutlet NSWindow       *stimulusDialog;
}

@property IBOutlet NSTextField *contrastValuesText;
@property IBOutlet NSTextField *directionValuesText;
@property IBOutlet NSTextField *powerValuesText;
@property (readonly, strong) LLDigitalOut *digitalOut;
@property (assign) id nidaqTask;
@property (strong) NSArray *observerKeyArray;
@property OMStimTable *stimTable;
@property (strong) OMStimuli *stimuli;
@property (assign) long trialCounter;

- (IBAction)doGaborSettings:(id)sender;
- (IBAction)doSettings:(id)sender;

@end
