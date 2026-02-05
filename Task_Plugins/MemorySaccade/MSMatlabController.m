//
// MSMatlabController.m
// MemorySaccade
//

#import "MS.h"
#import "MSMatlabController.h"
#import "MSUtilities.h"
#import "MSSpikeController.h"
#import <Lablib/LLMatlabEngine.h>
#import <Lablib/LLMatlabController.h>

#define kMatlabInitScriptCommand    @"clear all; close all; dParams = []; dParams = MSMatlab(dParams);"
#define kMatlabDataPath             @"/Users/Shared/Data/Matlab/"
#define kMatlabScriptCommand        @"dParams = MSMatlab(dParams, file, trials);"
#define kMSMatlabTrialNumKey        @"MSMatlabTrialNum"
#define kTrialStartEventName        @"trialStart"

@implementation MSMatlabController : LLMatlabController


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
            [MSUtilities reset];
            break;
        case kSubjectPostAndReset:
            [MSUtilities postFileEvents];
            [MSUtilities reset];
            break;
        case kSubjectDefault:
            break;
    }
}

- (void)doDParams;
{
    [msTask.matlabEngine evalString:@"dParams = []; file = []; trials = []; dParams = MSMatlab(dParams);"];
}

//===============================================================================================================
// Trial events.  These are typically declared every trial, at the start of running, or at a reset
//

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)stimulusOnTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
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

- (void)goalOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)goalOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)targetOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)targetOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)delay:(NSData *)eventData eventTime:(NSNumber *)eventTime;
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

- (void)sampleZero:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void)spike0:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
    
}
- (void)spikeData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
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

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
    
    
    // Delay MATLAB operations to allow spike0 to collect intertrial data (~200 ms)
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [msTask.matlabEngine evalString:kMatlabScriptCommand];
        
        // Build path manually (customized to your existing structure)
        NSString *basePath = @"/Users/Shared/Data/MemorySaccade";  // adjust if needed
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
        [msTask.matlabEngine evalString:saveCommand];
    });

        // Save workspace
        //    [self saveMatlabWorkspace];
        //    [msTask.matlabEngine evalString:
        //            @"if exist('tmpFig','var'), dParams.figure = tmpFig; clear tmpFig; end"];
}

- (void) trialStart:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
    [msTask.matlabEngine evalString:kMatlabScriptCommand];
    [self saveMatlabWorkspace];
}

- (void)trialLongs:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processTrialEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

@end
