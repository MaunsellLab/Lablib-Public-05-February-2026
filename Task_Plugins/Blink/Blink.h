//
// Blink.h
// Blink
//
// Copyright 2006-2026 All rights reserved.
//

#import "AB.h"
#import "ABStateSystem.h"
#import "ABStateSystem.h"
#import "Quest.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>

@interface Blink:LLTaskPlugIn {

}

@property BlockStatus blockStatus;
@property (strong) IBOutlet NSArrayController *delayArrayController;
@property BOOL resetFlag;
@property Quest *q;
@property (strong, nonatomic) ABStimuli *stimuli;
@property TrialDesc trial;
@property long trialCounter;
@property BlockStatus *pBS;

@end

