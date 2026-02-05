//
// PRFIntertrialState.m
// PlaidRFMap
//
// Copyright 2006-2025 All rights reserved.
//

#import "PRFIntertrialState.h"
#import "PRFStateSystem.h"
#import "PRFUtilities.h"

@implementation PRFIntertrialState

- (void)stateAction;
{
    BlockStatus status = task.blockStatus;

    [task.dataController startDevices];                  // must start device in case we come from idle state
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kPRFIntertrialMSKey]];
    eotCode = kEOTCorrect;                            // default eot code is correct
    [PRFUtilities readBlockParameters];
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)&status];
    if (![self selectTrial]) {
        task.mode = kTaskIdle;                    // all blocks have been done
    }
}

- (NSString *)name;
{
    return @"PRFIntertrial";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"PRFStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next

- (BOOL)selectTrial;
{
    long c0, c1, contrasts, repsDone;
    StimDesc stimDesc;
    extern long argRand;
    BlockStatus status = task.blockStatus;

    // First check whether we've completed block

    if (status.stimRemainingThisBlock <= 0) {
        for (c0 = repsDone = 0; c0 < status.contrasts; c0++) {
            for (c1 = repsDone = 0; c1 < status.contrasts; c1++) {
                status.contrastsDone[c0][c1] = 0;
            }
        }
        status.stimRemainingThisBlock = status.contrasts * status.contrasts;
        status.blocksDone++;
    }
    task.blockStatus = status;                      // save block status; all subsequence access is read-only

    // If we have done all the requested blocks, return now

    if (status.blocksDone >= status.blockLimit) {
        return NO;
    }

    // If we have lead sequence stimuli to do, do a lead sequence stimulus

    if (status.leaderStimRemaining > 0) {
        trial.stimType = kLeaderStim;
        contrasts = status.contrasts;
        trial.stimIndex = (status.nextStimIndex + contrasts * contrasts - status.leaderStimRemaining)
                                                            % (contrasts * contrasts);
    }

    // Otherwise, decide which orientation change to do, and whether it will be valid or invalid
    else {
        trial.stimType = kNormalStim;
        trial.stimIndex = status.nextStimIndex;
    }
    stimDesc = [task.stimuli stimDescForIndex:trial.stimIndex];
    trial.contrast0Index = stimDesc.contrast0Index;
    trial.contrast1Index = stimDesc.contrast1Index;
    trial.contrast0Value = stimDesc.contrast0Value;
    trial.contrast1Value = stimDesc.contrast1Value;
    trial.stimulusMS = [[NSUserDefaults standardUserDefaults] integerForKey:kPRFStimDurationMSKey];
    trial.poststimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kPRFPoststimMSKey];
    return YES;
}

@end
