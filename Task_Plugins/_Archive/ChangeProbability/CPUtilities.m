//
//  CPUtilities.m
//  ChangeProbability
//
//  Created by John Maunsell on 6/23/12.
//  Copyright (c) 2012 Harvard Medical School. All rights reserved.
//

#import "CPUtilities.h"
#import "CP.h"

enum {kUseLeftEye = 0, kUseRightEye, kUseBinocular};

NSString *CPEyeToUseKey = @"CPEyeToUse";

@implementation CPUtilities

+ (void)announceEvents;
{
    long lValue;
    char *idString = "ChangeProbability Version 1.0";

    [[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

    [[task dataDoc] putEvent:@"gabor" withData:(Ptr)[[stimuli gabor] gaborData]];

    lValue = [[task defaults] integerForKey:CPPrecueMSKey];
    [[task dataDoc] putEvent:@"precueMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:CPPreSampleMSKey];
    [[task dataDoc] putEvent:@"preStimMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:CPRespTimeMSKey];
    [[task dataDoc] putEvent:@"responseTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:CPTooFastMSKey];
    [[task dataDoc] putEvent:@"tooFastTimeMS" withData:(Ptr)&lValue];
}

+ (NSPoint)azimuthAndElevationForResp:(TrialDesc)trial responseType:(long)type;
{
    LLGabor *gabor;
	NSPoint aziEle;
    
    switch (trial.probeSide) {
        case kLeftLoc:
            gabor = (type == kCorrectLoc) ? [stimuli leftGabor] : [stimuli rightGabor];
            break;
        case kRightLoc:
        default:
            gabor = (type == kCorrectLoc) ? [stimuli rightGabor] : [stimuli leftGabor];
            break;
    }
    aziEle.x = [gabor azimuthDeg];
    aziEle.y = [gabor elevationDeg];
	return aziEle;
}

+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([[task defaults] integerForKey:CPEyeToUseKey]) {
        case kUseLeftEye:
        default:
            inWindow = [window inWindowDeg:([task currentEyesDeg])[kLeftEye]];
            break;
        case kUseRightEye:
            inWindow = [window inWindowDeg:([task currentEyesDeg])[kRightEye]];
            break;
        case kUseBinocular:
            inWindow = [window inWindowDeg:([task currentEyesDeg])[kLeftEye]] && 
                                    [window inWindowDeg:([task currentEyesDeg])[kRightEye]];
            break;
    }
    return inWindow;
}

+ (RepStatus *)repStatus:(BlockStatus *)pBS;
{
    long index;
    static RepStatus r;
    
    r.validRepsDone = r.invalidRepsDone = r.validRepsNeeded = r.invalidRepsNeeded = 0;
    for (index = 0; index < pBS->numChanges; index++) {
        r.validRepsDone += pBS->validRepsDone[index];
        r.invalidRepsDone += pBS->invalidRepsDone[index];
        r.validRepsNeeded += pBS->validReps[index];
        r.invalidRepsNeeded += pBS->invalidReps[index];
    }
    r.repsDone = r.validRepsDone + r.invalidRepsDone;
    r.repsNeeded = r.validRepsNeeded + r.invalidRepsNeeded;
    return &r;
}

+ (void)requestReset;
{
    if ([task mode] == kTaskIdle) {
        [self reset];
    }
    else {
        resetFlag = YES;
    }
}

+ (void)reset;
{
    long resetType = 0;
    
	[[task dataDoc] putEvent:@"reset" withData:&resetType];
}

+ (void)updateBlockStatus:(BlockStatus *)pBS;
{
    long index;
    RepStatus *pR;
	NSArray *changeArray;
	NSDictionary *entryDict;
    
	pBS->numChanges = [[task defaults] integerForKey:CPOriChangesKey];
	pBS->blockLimit = [[task defaults] integerForKey:CPBlockLimitKey];
	pBS->changeProb = [[task defaults] floatForKey:CPChangeProbKey];
    changeArray = [[task defaults] arrayForKey:CPOriChangeArrayKey];
    for (index = 0; index < pBS->numChanges; index++) {
        entryDict = [changeArray objectAtIndex:index];
        pBS->changes[index] = [[entryDict valueForKey:CPChangeKey] floatValue];
        pBS->validReps[index] = [[entryDict valueForKey:CPValidRepsKey] longValue];
        pBS->invalidReps[index] = [[entryDict valueForKey:CPInvalidRepsKey] longValue];
    }
	pBS->statesPerBlock = kNumStates;
	
    // If we've finished the trials for this state, we need to pick a new state

    pR = [CPUtilities repStatus:pBS];
    if (pR->repsDone >= pR->repsNeeded) {                                   // done with this state
        for (index = 0; index < pBS->numChanges; index++) {
            pBS->validRepsDone[index] = pBS->invalidRepsDone[index] = 0;
        }
 		pBS->doneStates[pBS->currentState]++;
        pBS->statesDoneThisBlock++;
		pBS->instructsDone = 0;
		
        // If we've finished all states for this block, then we need to advance to the next block and
        // pick a random state
		
		if (pBS->statesDoneThisBlock >= pBS->statesPerBlock) {
			pBS->blocksDone++;
			pBS->statesDoneThisBlock = 0;
            for (index = 0; index < kNumStates; index++) {
                pBS->doneStates[index] = 0;
            }
            pBS->currentState = rand() % kNumStates;
            NSLog(@"Set state to %ld", pBS->currentState);
        }
		else {
            do {                                                        // do remaining in/in condition
                pBS->currentState = (rand() % (kNumStates));
            } while (pBS->doneStates[pBS->currentState] > 0);
		}
    }
}

@end
