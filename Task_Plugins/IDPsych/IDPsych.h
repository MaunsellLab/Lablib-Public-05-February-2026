//
// IDPsych.h
// IDPsych
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDP.h"
#import "IDPStateSystem.h"
#import "IDPStateSystem.h"
#import "IDPStimuli.h"
#import <Lablib/LLStaircase.h>
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>

@interface IDPsych:LLTaskPlugIn {

    NSWindowController      *behaviorController;
    NSPoint                 currentEyesUnits[kEyes];
    NSArray                 *topLevelObjects;
}

@property LLStaircase *activeStaircase;
@property (readonly, strong) LLDigitalOut *digitalOut;
@property unsigned short keyCode;
@property (strong, readonly) NSArray *respWindows;
@property BOOL resetFlag;
@property (strong, readonly) NSMutableDictionary *staircases;
@property (strong) IDPStimuli *stimuli;
@property TrialDesc trial;
@property long trialCounter;

- (IBAction)doDotsSettings:(id)sender;
- (IBAction)doFixSettings:(id)sender;

@end

