//
//  OPMatlabController.m
//  OptiPulse
//
//  Created by John Maunsell on 1/7/17.
//

#import "OP.h"
#import "OPMatlabController.h"
#import "OPUtilities.h"

//#define kMatlabInitScriptCommand    @"clear all; close all; dParams = []; dParams = OPMatlab(dParams);"
//#define kMatlabDataPath             @"/Users/Shared/Data/Matlab/"
#define kMatlabScriptCommand        @"dParams = OPMatlab(dParams, file, trials);"

@implementation OPMatlabController : LLMatlabController

//===============================================================================================================
//
// The following are methods supporting LLDataEvents.  They are called by virtue of making the OPMatlabController
// an event observer when we activate (addObserver:self).
//
//===============================================================================================================
// File events.  These are typically declared once, at the start of running, or at a reset
//

- (void)acquireMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)blockLimit:(NSData *)eventData eventTime:(NSNumber *)eventTime;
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

- (void)rewardedLimitMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)responseLimitMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)subjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    switch ([super doSubjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime]) {
        case kSubjectReset:
            [OPUtilities reset];
            break;
        case kSubjectPostAndReset:
            [OPUtilities postFileEvents];
            [OPUtilities reset];
            break;
        case kSubjectDefault:
            break;
    }
}

- (void)tooFastMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

//===============================================================================================================
// Trial events.  These are typically declared every trial, at the start of running, or at a reset
//

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    static long lastTrialNum = -1;

    if (lastTrialNum != trialNum) {                         // just once per trial
        [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
        lastTrialNum = trialNum;
    }
}

- (void)falseHitRate:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)powerMW:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)minRunTimeS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)reactTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)rewardUL:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)sampleZero:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)spike0:(NSData *)eventData eventTime:(NSNumber *)eventTime;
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
    long theEOTCode;

    [eventData getBytes:&theEOTCode length:sizeof(long)];
//    if (theEOTCode != kEOTQuit) {                              // don't send to Matlab; screws up trial count
        [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
        [self evalString:kMatlabScriptCommand];
        [self saveMatlabWorkspace];
//    }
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

- (void)visualStimValue:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}



@end
