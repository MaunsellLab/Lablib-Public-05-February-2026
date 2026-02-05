//
// MSEndtrialState.m
//
// Copyright 2006-2024. All rights reserved.
//

#import "MSEndtrialState.h"
#import "MS.h"
#import "MSUtilities.h"
#import "MSSpikeController.h"

#define kMinTrials      4
#define kInterRewardS   0.75

@implementation MSEndtrialState

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
    }
    return self;
}

- (void)stateAction
{
    [msTask.stimuli stopAllStimuli];
    
    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    long trialCertify = 0L;
    if (![msTask.stimuli monitor].success) {
        trialCertify |= (0x1 << kCertifyVideoBit);
    }
    
    // Don't do anything on trials stopped by the user
    if (msTask.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        [msTask.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
        [msTask.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
        NSArray *names = [NSArray arrayWithObjects:@"trialCertify", @"trialEnd", nil];
        float data[] = {trialCertify, eotCode};
        [msTask.digitalOut outputEventNames:names withData:data];
        return;
    }

    eotCode = msTask.behaveMonitor.eotCode;
    // get the preliminary eotCode from the behaveMonitor
    // kEOTCorrect : eye left the fixation window after the target appeared and before the reaction time limit
    // kEOTWrong   : eye left the fixation window before the target appeared
    // kEOTFailed  : eye failed to leave the fixation window within the response time window
    // We need to decide where the saccade ended up and classify the trial outcome (MSResult: hit, miss and FA).
    // MSResult == Miss: eye failed to leave the fixation window within the response time window
    //                   & eye left the fixation window after the target appeared and before the reaction time limit
    //                     but failed to reach the response window
    // MSResult == FA:   eye left the fixation window before the target appeared
    //                   & saccade was to the target
    
    long MSResult = -1;
    if (eotCode == kEOTCorrect || eotCode == kEOTWrong) {
        BOOL targetResp = [msTask.behaveMonitor inWindow:msTask.respWindow];
        if (eotCode == kEOTWrong) {                        // left fixation window before response allowed
            eotCode = (!targetResp) ? kEOTBroke : kEOTWrong ;
            MSResult = (!targetResp) ? -1 : kFA ;
        }
        else if (eotCode == kEOTCorrect) {                           // left fixation window during the response period
            MSResult = (targetResp) ? kHit : kMiss;
            eotCode  = (targetResp) ? kEOTCorrect : kEOTFailed ; // correct (hit) or saccade was not to the target (miss)
//            eotCode  = (targetResp) ? kEOTCorrect : kEOTWrong ; // correct (hit) or saccade was not to the target (FA)
        }
    }
    if (eotCode == kEOTFailed) {                        // left fixation window before response allowed
        MSResult = kMiss;
    }
    [msTask.dataDoc putEvent:@"memorySaccadeResult" withData:&MSResult];
    long reactTimeMS = [msTask.behaveMonitor reactTimeMS];
    [msTask.dataDoc putEvent:@"reactTimeMS" withData:&reactTimeMS];

    expireTime = [LLSystemUtil timeFromNow:[msTask.defaults integerForKey:kMSPostResponseMSKey]];

    switch (eotCode) {
        case kEOTCorrect:
            redoError = NO;
            redoIncomplete = NO;
            if (trialCertify == 0L) {
                msTask.pBS->repsDone++;
                if (msTask.pT->visuallyGuided) {
                    msTask.pBS->visualRepsRemaining[msTask.pT->positionIndex]--;
                } else {
                    msTask.pBS->repsRemaining[msTask.pT->positionIndex]--;
                }
            }
            break;
        case kEOTFailed:
            [msTask playSoundNamed:@"failed"];
            redoError = [[NSUserDefaults standardUserDefaults] boolForKey:kMSRedoErrorKey];
            redoIncomplete = NO;
            break;
        case kEOTWrong:
            [msTask playSoundNamed:@"wrong"];
            redoError = [[NSUserDefaults standardUserDefaults] boolForKey:kMSRedoErrorKey];
            redoIncomplete = NO;
           break;
        case kEOTIgnored:
            [msTask playSoundNamed:@"wrong"];
            break;
        case kEOTBroke:
            redoIncomplete = [[NSUserDefaults standardUserDefaults] boolForKey:kMSRedoIncompleteKey];
            // Fall through
        default:
            [msTask playSoundNamed:@"broke"];
            break;
    }
    [msTask.behaveMonitor doRewardForEOT:eotCode];
    [msTask.dataDoc putEvent:@"incompleteCode" withData:&incompleteCode];
    [msTask.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [msTask.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    [msTask.digitalOut outputEventName:@"trialEnd" withData:eotCode];

    if (msTask.resetFlag) {
        [MSUtilities reset];
        msTask.resetFlag = NO;
    }
    if (msTask.mode == kTaskStopping || msTask.mode == kTaskEnding) {     // Requested to stop or quit
        msTask.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"MSEndtrial";
}

- (LLState *)nextState;
{
    if (msTask.mode == kTaskIdle) {
        return [msTask.stateSystem stateNamed:@"MSIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [msTask.stateSystem stateNamed:@"MSIntertrial"];
    }
    else {
        return nil;
    }
}

@end
