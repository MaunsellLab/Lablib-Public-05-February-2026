//
// IDPhys3.h
// IDPhys3
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDM.h"
#import "IDMStateSystem.h"
#import "IDMStimuli.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>
@class IDMLocBias;

@interface IDPhys3:LLTaskPlugIn {
}

@property (readonly, strong) LLDigitalOut *digitalOut;
@property (strong) IDMLocBias *locBias;
@property BlockStatus *pBS;                                 // We need a pointer to make assignments, using IDMTask.pBS->*
@property (strong, readonly) NSArray<LLEyeWindow *> *respWindows;
@property BOOL resetFlag;
@property (strong) IDMStimuli *stimuli;
@property TrialDesc trial;
@property long trialCounter;

@property (strong) IBOutlet NSTableView *cohDecTable;
@property (strong) IBOutlet NSTableView *cohIncTable;
@property (strong) IBOutlet NSButton *fixedStartCohButton;
@property (strong) IBOutlet NSTextField *fixedStartCohText;
@property (strong) NSArray *observerKeyArray;

- (IBAction)doDotsNoise:(id)sender;
- (IBAction)doDotsSettings:(id)sender;
- (IBAction)doDecFixSettings:(id)sender;
- (IBAction)doIncFixSettings:(id)sender;


@end

