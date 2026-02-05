//
// SDTMatlabController.m
// SignalDetection5
//
// Copyright 2018-2026 All rights reserved.
//
//
#import "SDTMatlabController.h"
#import "SDTUtilities.h"
#import "SDTSpikeController.h"

#define kMatlabInitScriptCommand    @"clear all; close all; dParams = []; dParams = SDTMatlab(dParams);"
#define kMatlabDataPath             @"/Users/Shared/Data/Matlab/"
#define kMatlabScriptCommand        @"dParams = SDTMatlab(dParams, file, trials);"
#define kSDTMatlabTrialNumKey        @"SDTMatlabTrialNum"
#define kTrialStartEventName        @"trialStart"

@implementation SDTMatlabController : LLMatlabController


//===============================================================================================================
//
// The following are methods supporting LLDataEvents.  They are called by virtue of making the OPMatlabController
// an event observer when we activate (addObserver:self).
//
//===============================================================================================================
//
// File events.  These are typically declared once, at the start of running, or at a reset
// Task settings.

- (void)acquireMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)intertrialMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)blockLimit:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)syntheticData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)tooFastMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)subjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    switch ([super doSubjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime]) {
        case kSubjectReset:
            [SDTUtilities reset];
            break;
        case kSubjectPostAndReset:
            [SDTUtilities postFileEvents];
            [SDTUtilities reset];
            break;
        case kSubjectDefault:
            break;
    }
}

- (void)doDParams;
{
    [self evalString:@"dParams = []; file = []; trials = []; dParams = SDTMatlab(dParams);"];
}

//===============================================================================================================
// Trial events.  These are typically declared every trial, at the start of running, or at a reset
//

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)trialDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)trialSide:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)stimDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)pulseTrainData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)fixOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)fixate:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)stimulusOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)stimulusOnTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)laserOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)targetSpots:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)fixOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)react:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)saccade:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)juiceOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)spike0:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
    
}

- (void)spikeZero:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)signalDetectResult:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
    
    // Delay MATLAB operations to allow spike0 to collect intertrial data (~200 ms)
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self evalString:kMatlabScriptCommand];
        
        // Build path manually (customized to your existing structure)
        NSString *basePath = @"/Users/Shared/Data/SignalDetection5";  // adjust if needed
        NSString *subjectFolder = [NSString stringWithFormat:@"%@/%ld/MatFiles", basePath, (long)self->subjectNumber];
        [[NSFileManager defaultManager] createDirectoryAtPath:subjectFolder
                                  withIntermediateDirectories:YES
                                                   attributes:nil
                                                        error:nil];
        NSString *fileName = [NSString stringWithFormat:@"%@.mat", [self->dateFormatter stringFromDate:[NSDate date]]];
        NSString *fullPath = [subjectFolder stringByAppendingPathComponent:fileName];
        
        // Generate the MATLAB save command while temporarily removing figure from dParams
        NSString *saveCommand = [NSString stringWithFormat:
                                 @"if exist('dParams','var') && isfield(dParams,'figure'), "
                                 "tmpFig = dParams.figure; dParams = rmfield(dParams,'figure'); end; "
                                 "save('%@', 'dParams', 'file', 'trials'); "
                                 "if exist('tmpFig','var'), dParams.figure = tmpFig; clear tmpFig; end;", fullPath];
        [self evalString:saveCommand];
    });
    
//    [self evalString:kMatlabScriptCommand];
//    [self saveMatlabWorkspace];
}

- (void) trialStart:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
    [self evalString:kMatlabScriptCommand];
    [self saveMatlabWorkspace];
}

- (void)trialLongs:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

@end
