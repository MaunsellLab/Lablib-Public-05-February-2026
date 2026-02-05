//
// STCMatlabController.m
// Staircase
//
// Copyright 2017-2026 All rights reserved.
//

#import "STCMatlabController.h"
#import "STCUtilities.h"

#define kMatlabScriptCommand        @"dParams = STCMatlab(dParams, file, trials);"

@implementation STCMatlabController : LLMatlabController

-(void)initWorkspace;
{
    [STCUtilities postFileEvents];
    [STCUtilities reset];
}

//===============================================================================================================
//
// The following are methods supporting LLDataEvents.  They are called by virtue of making the STCMatlabController
// an event observer when we activate (addObserver:self).
//
//===============================================================================================================
// File events.  These are typically declared once, at the start of running, or at a reset

- (void)acquireMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)intertrialMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)intertrialJitterPC:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)preStimMaxMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)preStimMinMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)reactMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)subjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    switch ([super doSubjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime]) {
        case kSubjectReset:
            [STCUtilities reset];
            break;
        case kSubjectPostAndReset:
            [STCUtilities postFileEvents];
            [STCUtilities reset];
            break;
        case kSubjectDefault:
            break;
    }
}

- (void)syntheticData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)tooFastMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

//===============================================================================================================
// Trial events.  These are typically declared every trial, at the start of running, or at a reset
//

- (void)acquireTimeS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    static long lastTrialNum = -1;

    if (lastTrialNum != trialNum) {                         // just once per trial
        [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
        lastTrialNum = trialNum;
    }
}

- (void)leverEvent:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)lickEndTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)lickStartTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)minRunTimeS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)contrastPC:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)leverDown:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)leverUp:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)photodiodeTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)questResults:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)reactTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)reward:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)sampleZero:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)startPrestim:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)stimulusOnTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)totalRunTimeS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
    [self evalString:kMatlabScriptCommand];
    [self saveMatlabWorkspace];
    if (task.mode != kTaskRunning) {
        [self saveFigureAsPDF];
    }
}

- (void) trialStart:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)trialLongs:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)spike0:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

@end
