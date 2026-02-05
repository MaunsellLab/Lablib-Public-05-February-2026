//
//  ARFIntertrialState.m
//  ARFMap Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003-2020 All rights reserved.
//

#import "ARFIntertrialState.h"
#import "ARFUtilities.h"

@implementation ARFIntertrialState

- (void)stateAction {

    long intertrialMS; //, intertrialJitterPC, intertrialJitterMS;
    intertrialMS = [[NSUserDefaults standardUserDefaults] integerForKey:ARFIntertrialMSKey];
    expireTime = [LLSystemUtil timeFromNow:intertrialMS];
    eotCode = kEOTCorrect;							// default eot code is correct
    
	//incompleteCode = -1;                            // default is not an incomplete trial
    //isSaccadeEarly = NO;
    //isSaccadeTooFast = NO;
    
    if (![self selectTrial]) {
        [task setMode:kTaskIdle];					// all blocks have been done
        return;
    }
    [[task dataDoc] putEvent:@"blockStatus" withData:(void *)&blockStatus];
    
    // update the fixtation
    //[stimuli makeStimuli:&trial];
    [fixWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] floatForKey:ARFFixWindowWidthDegKey]];
    [task.dataController startDevice];
}

- (NSString *)name {

    return @"ARFIntertrial";
}

- (LLState *)nextState {

    if ([task mode] == kTaskStopping) {
        eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"ARFEndtrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"ARFStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.
- (BOOL)selectTrial;
{

    
    long repsRemaining, totalRepsThisBlock;//, fixateMS, fixJitterMS, fixJitterPC;
    
    BlockStatus *pBS = &blockStatus;
    
    // Check that the user hasn't changed any of the entries affecting block size
    [ARFUtilities updateBlockStatus];
    
    // fixation
    //fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:ARFFixateMSKey];
    //fixJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:ARFFixateJitterPCKey];
    //if (fixJitterPC > 0){
    //    fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
    //    fixateMS += rand() % (fixJitterMS + 1);
   // }
    //trial.fixateMS = fixateMS;

    
    // Redo previous trial?
    
    //trial.redoingError = redoError;
    //trial.redoingIncomplete = redoIncomplete;
    //if (trial.redoingIncomplete || trial.redoingError) {
    //    return YES;
    //}
    
    trial.toneDuration = 100*(1 + [[NSUserDefaults standardUserDefaults] integerForKey:ARFToneDurationMSKey]);
    trial.toneIntensity = [[NSUserDefaults standardUserDefaults] integerForKey:ARFToneIntensityKey];
    
    
    // Sum up all the repsRemaining (different from repsRemaining as it includes both valid and invalids)
    repsRemaining = 0;
    repsRemaining += pBS->repsRemaining;
    
    // Next block?
    totalRepsThisBlock = blockStatus.noResps;
    if (repsRemaining < 1) {
        if (pBS->repsDone >= totalRepsThisBlock) {
            pBS->blocksDone++;
        }
        blockStatus.repsRemaining = blockStatus.noResps;
//        repsRemaining = totalRepsThisBlock;
        pBS->repsDone = 0;
    }
    
    NSLog(@"Trial# =  %ld", (1 + pBS->repsDone));
    NSLog(@"Block# =  %ld", (1 + pBS->blocksDone));
    
    // Finished with all blocks?
    if (pBS->blocksDone >= pBS->blockLimit) {
        return NO;                                              // time to stop
    }
 
    // Other parameters

    trial.rewardMS = [[NSUserDefaults standardUserDefaults] integerForKey:ARFRewardMSKey];
    
    return YES;
}



@end
