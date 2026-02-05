//
// SDTPostSaccadeState.m
// SignalDetection5
//
// Created by Supriya Ghosh on 3/1/24.
//

#import "SDTPostSaccadeState.h"
#import "SDTUtilities.h"
#import "SDTStimuli.h"
#import <Lablib/LLVisualStimParams.h>

@implementation SDTPostSaccadeState

- (void)stateAction {

    [task.dataDoc putEvent:@"postSaccade"];
    [task.digitalOut outputEventName:@"postSaccade" withData:0];
    long eotCode2 = task.behaveMonitor.eotCode;         // get the preliminary eotCode from the monitor
    float targetSpotAlpha = 1;
    float nonTargetSpotAlpha = 1;
    NSColor *targetForeColor    = task.stimuli.targetSpot.foreColor;
    NSColor *nonTargetForeColor = task.stimuli.nonTargetSpot.foreColor;
    NSColor *correctColor = [NSColor colorWithDeviceRed:0.95 green:0.95 blue:0.00 alpha:1.0];
    //NSLog(@"eotCode2:  %ld", eotCode2);
   
    if (eotCode2 == kEOTCorrect) {                      // left the window during response period
        BOOL targetResp = [task.behaveMonitor inWindow:targetWindow];
        BOOL nonTargetResp = [task.behaveMonitor inWindow:nonTargetWindow];
        
       if ((!targetResp && !nonTargetResp && trial.validTrial) ) {      // for free run w/o eyeLink
            targetSpotAlpha = (!trial.nonTargetTrial) ? 1 : 0.0;
            nonTargetSpotAlpha = (trial.nonTargetTrial) ? 1 : 0.0;
            targetForeColor = (!trial.nonTargetTrial) ? correctColor : targetForeColor;
            nonTargetForeColor = (trial.nonTargetTrial) ? correctColor : nonTargetForeColor;
        }
        
        if (targetResp )  {
            targetSpotAlpha    = (targetResp) ? 1 : 0.0;
            nonTargetSpotAlpha = (targetResp) ? 0.0 : 1;
          }
        else if (nonTargetResp) {
            targetSpotAlpha    = (nonTargetResp) ? 0.0 : 1;
            nonTargetSpotAlpha = (nonTargetResp) ? 1 : 0.0;
          }

        
        // ***used at the time of initial traing***
        if ((targetResp && !trial.nonTargetTrial && trial.validTrial) || (nonTargetResp && trial.nonTargetTrial && trial.validTrial)) {      // correct target
            targetSpotAlpha = (targetResp) ? 1 : 0.0;
            nonTargetSpotAlpha = (targetResp) ? 0.0 : 1;
            targetForeColor = (targetResp) ? correctColor : targetForeColor;
            nonTargetForeColor = (nonTargetResp) ? correctColor : nonTargetForeColor;
        }
        else if ((targetResp && trial.nonTargetTrial && trial.validTrial) || (nonTargetResp && !trial.nonTargetTrial && trial.validTrial)) { // wrong target

            // ***used at the time of initial traing***
             targetSpotAlpha =  1;
             nonTargetSpotAlpha = 1;
        }
        
    }
    [task.stimuli.targetSpot directSetForeColor:[targetForeColor colorWithAlphaComponent:targetSpotAlpha]];
    [task.stimuli.nonTargetSpot directSetForeColor:[nonTargetForeColor colorWithAlphaComponent:nonTargetSpotAlpha]];
   
    expireTime = [LLSystemUtil timeFromNow: [[NSUserDefaults standardUserDefaults]        integerForKey:kSDTPostSaccadeDelayMSKey]];
}

- (NSString *)name;
{
    return @"SDTPostSaccade";
}

- (LLState *)nextState;
{
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"SDTEndtrial"];
    }
    return nil;
}

@end
