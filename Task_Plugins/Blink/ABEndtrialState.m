//
// ABEndtrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "ABEndtrialState.h"
#import "AB.h"
#import "ABUtilities.h"
#import <Lablib/LLSystemUtil.h>

@interface ABEndtrialState()

@property (assign) LLReward reward;

@end

@implementation ABEndtrialState
{
    dispatch_queue_t backgroundQueue;
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        backgroundQueue = dispatch_queue_create("org.lablib.blink.ABEndtrialState", NULL);
    }
    return self;
}

- (void)stateAction;
{
    EOTType eotCode;
    MyEOTTypes rightEOTType, leftEOTType;

    if (abTask.mode == kTaskIdle) {
        [abTask.stimuli stopAllStimuli];
        eotCode = kEOTQuit;
        rightEOTType = leftEOTType = (MyEOTTypes)kEOTQuit;
        return;
    }
    
    long doFA = rand() % 4;
    float tooFastS = [abTask.defaults integerForKey:kABTooFastMSKey] / 1000.0;
    BOOL doFreeRun = [abTask.defaults boolForKey:kABDoFreeRunKey];
    long reactTimeMS = -1;
    if (abTask.stimuli.rightArrowResponseS > 0) {
        if (abTask.trial.type == kLeftTrial ||
                    abTask.stimuli.rightArrowResponseS < (abTask.stimuli.rightRespTargetOnS + tooFastS)) {
            rightEOTType = kMyEOTFalseAlarm;
        }
        else {
            reactTimeMS = (abTask.stimuli.rightArrowResponseS - abTask.stimuli.rightRespTargetOnS) * 1000.0;
            rightEOTType = kMyEOTHit;
        }
    }
    else {
        rightEOTType = (abTask.trial.type == kLeftTrial) ? kMyEOTCorrectReject : kMyEOTMiss;
    }
    if (doFreeRun && doFA == 0) {
        rightEOTType = kMyEOTFalseAlarm;
    }
    [abTask.dataDoc putEvent:@"rightReactMS" withData:&reactTimeMS];
    [[abTask dataDoc] putEvent:@"rightRespEOT" withData:&rightEOTType];
    
    reactTimeMS = -1;
    if (abTask.stimuli.leftArrowResponseS > 0) {
        if (abTask.trial.type == kRightTrial ||
                    abTask.stimuli.leftArrowResponseS < (abTask.stimuli.leftRespTargetOnS + tooFastS)) {
            leftEOTType = kMyEOTFalseAlarm;
       }
        else {
            reactTimeMS = (abTask.stimuli.leftArrowResponseS - abTask.stimuli.leftRespTargetOnS) * 1000.0;
            leftEOTType = kMyEOTHit;
        }
    }
    else {
        leftEOTType = (abTask.trial.type == kRightTrial) ? kMyEOTCorrectReject : kMyEOTMiss;
    }
    if (doFreeRun && doFA == 0) {
        leftEOTType = kMyEOTFalseAlarm;
    }
    [abTask.dataDoc putEvent:@"leftReactMS" withData:&reactTimeMS];
    [[abTask dataDoc] putEvent:@"leftRespEOT" withData:&leftEOTType];
    
    [self tallyTrialWithRightOutcome:rightEOTType leftOutCome:leftEOTType];
    abTask.stimuli.rightRespTargetOnS = abTask.stimuli.leftRespTargetOnS = 0;
    abTask.stimuli.leftArrowResponseS = abTask.stimuli.rightArrowResponseS = 0;

    long trialCertify = ([abTask.stimuli monitor].success) ? 0 : (0x1 << kCertifyVideoBit);
    expireTime = [LLSystemUtil timeFromNow:0];                    // no delay, except for breaks (below)
    [abTask.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    eotCode = 0;
    [abTask.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    if (abTask.resetFlag) {
        [ABUtilities reset];
        abTask.resetFlag = NO;
    }
    
    // By now the blockStatus should be preped and in a good state for the next makeTrial
    dispatch_async(backgroundQueue, ^{
        [abTask.stimuli makeTrial];                                         // refill the trial data buffers
    });
    if (abTask.mode == kTaskStopping || abTask.mode == kTaskEnding) {       // Requested to stop or quit
        abTask.mode = kTaskIdle;
        [abTask.stimuli stopAllStimuli];
    }
}

- (NSString *)name;
{
    return @"ABEndtrial";
}

- (LLState *)nextState;
{
    if (abTask.mode == kTaskIdle) {
        return (abTask.stimuli.stimulating) ? nil : [abTask.stateSystem stateNamed:@"ABIdle"];
    }
    return [abTask.stateSystem stateNamed:@"ABStartStim"];
}

- (void)tallyTrialWithRightOutcome:(long)rightEOTType leftOutCome:(long)leftEOTType;
{
    TrialType type = abTask.trial.type;
    long delay = abTask.trial.delayIndex;
    BlockStatus *pBS = abTask.pBS;
    NSLog(@"Trial of type %d delayIndex %ld tallied", type, delay);
    if ((rightEOTType == kMyEOTFalseAlarm && type != kLeftTrial) || (leftEOTType == kMyEOTFalseAlarm && type != kRightTrial)) {
        NSLog(@"tally: disqualifying FA");
        return;
    }
    if (++pBS->repsDone[type][delay] <= pBS->numRepsEachDelay[delay] * (pBS->blocksDone + 1)) {
        pBS->numDoneThisBlock++;
        NSLog(@"tally: numDoneThisBlock set to %ld", pBS->numDoneThisBlock);
    }
    else {
        pBS->numDoneFutureBlocks++;
        NSLog(@"tally: numDoneFutureBlocks set to %ld", pBS->numDoneFutureBlocks);
    }
    NSLog(@"   Done table is now:");
    for (long index = 0; index < 4; index++) {
        NSLog(@"  repsDone[%ld]: %ld %ld %ld %ld", index,
              pBS->repsDone[index][0],
              pBS->repsDone[index][1],
              pBS->repsDone[index][2],
              pBS->repsDone[index][3]);
    }
    if (pBS->numDoneThisBlock >= pBS->totalRepsPerBlock) {      // finished a block
        long numBlocksPause = [[NSUserDefaults standardUserDefaults] integerForKey:kABNumBlocksPauseKey];
        if (++pBS->blocksDone >= pBS->blockLimit || (pBS->blocksDone % numBlocksPause) ==0) {
            [abTask.stimuli stopAllStimuli];
            abTask.mode = kTaskStopping;
        }
        pBS->numDoneThisBlock = pBS->numDoneFutureBlocks = 0;
        for (long tIndex = 0; tIndex < kNumTrialTypes; tIndex++) {
            for (long dIndex = 0; dIndex < pBS->numDelays; dIndex++) {
                long repsDone = pBS->repsDone[tIndex][dIndex];
                if (repsDone >= 0) {
                    repsDone -= pBS->blocksDone * repMultiplier(tIndex);
                    if (repsDone > pBS->numRepsEachDelay[dIndex]) {
                        pBS->numDoneFutureBlocks += repsDone - pBS->numRepsEachDelay[dIndex];
                        repsDone = pBS->numRepsEachDelay[dIndex];
                    }
                    pBS->numDoneThisBlock += repsDone;
                }
            }
        }
        NSLog(@"tally: Blocks done set numDoneThisBlock to %ld future %ld", pBS->numDoneThisBlock, pBS->numDoneFutureBlocks);
    }
}

/* Update the Quest values.  Quest performa very poorly if the false alarm rate (gamma) is set to zero.  Apparently
 this makes it easy for the PDF to be zero everywhere, something from which Quest cannot recover.  I did not sort
 out the algorithm in detail, but tracked the problem down to this.  The heart of the problem is in
 void _UpdateCond(register QCondition *qc, int index, int r) in q_updateCond.m.  If gamma is zero, then the arrays in
 qc->pResponse are sigmoids from 0 to 1 (or 1 to 0).  _UpdateCond multiplies the PDF (in qc->p) by qc->pResponse
 to update it.  If the PDF becomes narrow (locally non-zero), then it is easy for an update to set qc->p entirely
 to zero.  As far as I can tell, this never happens when gamma is non-zero, because then qc->pResponses never goes
 to zero, and the PDF remains positive over at least half its range.  JHRM 180225
 */

- (void)updateTrial:(BOOL)valid result:(BOOL)correct;
{
    Quest *pQ = abTask.q;
    Quest tempQ = *abTask.q;
    QuestResults qResults;
    
    qResults.valid = valid;
    if (valid) {
        QuestUpdate(pQ, kQuestCondition, 123, correct);
        pQ->thresholdEstimate[kQuestCondition] = QuestMean(pQ, kQuestCondition);
        if (isnan(pQ->thresholdEstimate[kQuestCondition])) {
            pQ->thresholdEstimate[kQuestCondition] = QuestMean(&tempQ, kQuestCondition);
        }
    }
    qResults.trials = pQ->qConds[kQuestCondition]->trialsTotal;
    qResults.threshold = pQ->thresholdEstimate[kQuestCondition];
    qResults.confidenceInterval = q_error(pQ->qConds[kQuestCondition]);
    [abTask.dataDoc putEvent:@"questResults" withData:(void *)&qResults];
}

@end
