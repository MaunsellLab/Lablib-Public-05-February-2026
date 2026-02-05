//
// ASTPostSaccadeState.m
// AttendTuning
//
// Created by Supriya Ghosh on 3/1/24.
//

#import "ASTPostSaccadeState.h"
#import "ASTUtilities.h"
#import "ASTStimuli.h"
#import <Lablib/LLVisualStimParams.h>

@implementation ASTPostSaccadeState

- (void)stateAction {

    //[task.dataDoc putEvent:@"postSaccade"];
    //[task.digitalOut outputEventName:@"saccade" withData:0];
    long eotCode2 = task.behaveMonitor.eotCode;         // get the preliminary eotCode from the monitor
    float targetSpotAlpha = 1;
    float nonTargetSpotAlpha = 1;
    //NSLog(@"eotCode2:  %ld", eotCode2);
   
    if (eotCode2 == kEOTCorrect) {                      // left the window during response period
        BOOL targetResp = [task.behaveMonitor inWindow:targetWindow];
        BOOL nonTargetResp = [task.behaveMonitor inWindow:nonTargetWindow];
        
       if ((!targetResp && !nonTargetResp && trial.validTrial) ) {      // for free run w/o eyeLink
            targetSpotAlpha = (!trial.nonTargetTrial) ? 1 : 0.0;
            nonTargetSpotAlpha = (trial.nonTargetTrial) ? 1 : 0.0;
        }
        
        if (targetResp )  {
            targetSpotAlpha    = (targetResp) ? 1 : 0.0;
            nonTargetSpotAlpha = (targetResp) ? 0.0 : 1;
          }
        else if (nonTargetResp) {
            targetSpotAlpha    = (nonTargetResp) ? 0.0 : 1;
            nonTargetSpotAlpha = (nonTargetResp) ? 1 : 0.0;
          }

        
//        // ***used at the time of initial traing***
//        if ((targetResp && !trial.nonTargetTrial && trial.validTrial) || (nonTargetResp && trial.nonTargetTrial && trial.validTrial)) {      // correct target
//            targetSpotAlpha = (!trial.nonTargetTrial) ? 1 : 0.0;
//            nonTargetSpotAlpha = (!trial.nonTargetTrial) ? 0.0 : 1;
//        }
//        else if ((targetResp && trial.nonTargetTrial && trial.validTrial) || (nonTargetResp && !trial.nonTargetTrial && trial.validTrial)) { // wrong target
//
//            // ***used at the time of initial traing***
//             targetSpotAlpha =  1;
//             nonTargetSpotAlpha = 1;
//            
//            //targetSpotAlpha = (trial.nonTargetTrial) ? 1 : 0.0;
//            //nonTargetSpotAlpha = (trial.nonTargetTrial) ? 0.0 : 1;
//        }
//        else if ((targetResp && trial.nonTargetTrial && !trial.validTrial) || (nonTargetResp && !trial.nonTargetTrial && !trial.validTrial)) { // wrong target
//             targetSpotAlpha = (targetResp) ? 1 : 0.0;
//             nonTargetSpotAlpha = (nonTargetResp) ? 1 : 0.0;
//            
//            //targetSpotAlpha = (trial.nonTargetTrial) ? 1 : 0.0;
//            //nonTargetSpotAlpha = (trial.nonTargetTrial) ? 0.0 : 1;
//        }
        
        
    }
    [task.stimuli.targetSpot directSetForeColor:[task.stimuli.targetSpot.foreColor colorWithAlphaComponent:targetSpotAlpha]];
    [task.stimuli.nonTargetSpot directSetForeColor:[task.stimuli.nonTargetSpot.foreColor colorWithAlphaComponent:nonTargetSpotAlpha]];
    
//    if (eotCode2 == kEOTCorrect) {                      // left the window during response period
//        BOOL targetResp = [task.behaveMonitor inWindow:targetWindow];
//        BOOL nonTargetResp = [task.behaveMonitor inWindow:nonTargetWindow];
//        NSLog(@"targetResp:  %d, nonTargetResp:  %d", targetResp, nonTargetResp);
//        //if (targetResp) {
//        if (trial.validTrial){
//            if (!trial.nonTargetTrial && targetResp){
//                [task.stimuli.nonTargetSpot directSetForeColor:[task.stimuli.nonTargetSpot.foreColor colorWithAlphaComponent:0.1]];
//            }
//            else if(trial.nonTargetTrial && nonTargetResp){
//                [task.stimuli.targetSpot directSetForeColor:[task.stimuli.targetSpot.foreColor colorWithAlphaComponent:0.1]];
//            }
//        }
//        if (!trial.validTrial){
//            if (targetResp){
//                [task.stimuli.nonTargetSpot directSetForeColor:[task.stimuli.nonTargetSpot.foreColor colorWithAlphaComponent:0.1]];
//            }
//            else if(nonTargetResp){
//                [task.stimuli.targetSpot directSetForeColor:[task.stimuli.targetSpot.foreColor colorWithAlphaComponent:0.1]];
//            }
//        }
//        
//    }
//   
   
   
    expireTime = [LLSystemUtil timeFromNow: [[NSUserDefaults standardUserDefaults]        integerForKey:ASTPostSaccadeDelayMSKey]];
 
    //expireTime = [LLSystemUtil timeFromNow: 200];
}

- (NSString *)name;
{
    return @"ASTPostSaccade";
}

- (LLState *)nextState;
{
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"ASTEndtrial"];
    }
    return nil;
}

@end
