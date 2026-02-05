//
// LLBehaveMonitorLick.m
// Lablib
//
// Copyright 2020-2026 All rights reserved.
//

#import <Lablib/LLBehaveMonitorLick.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLTaskPlugIn.h>

@interface LLBehaveMonitorLick()

@property double settleStartTimeS;

@end

@implementation LLBehaveMonitorLick : LLBehaveMonitor

// Process the occurrence of a single lick start

- (void)processLickStart:(long)lickTime;
{
    [self.dataDoc putEvent:@"lickStartTime" withData:&lickTime];
    if (self.doFreeRun) {
        return;
    }
    if (self.state == kBehaveStateSettle) {
        self.settleStartTimeS = [LLSystemUtil getTimeS];        // reset the settle clock
        self.numResettle = self.numResettle + 1;
        if (self.playResettleSounds) {
            [self.task playSoundNamed:@"failed"];
        }
    }
    else if (self.state == kBehaveStateReady) {
        self.responseTrialTimeMS = lickTime;                    // set response time
        [self processResponse];
    }
}

// When we get lever presses through the lab IO, it gives a leverUp or leverDown with a time of zero to signal
// the state of the lever at the start of a trial.  For the lab IO, that start trial information is handled in
// updateLastPretTimeMS.  But the synthetic data device doesn't do that for levers, so we subsume it here as well.

- (void)startTrial;
{
    [super startTrial];
    if (self.doFreeRun) {
        self.state = kBehaveStateReady;
    }
    else {
        self.state = kBehaveStateSettle;
        self.settleStartTimeS = self.acquireStartDayTimeS = [LLSystemUtil getTimeS]; // set the settle clock
    }
}

// Update is called periodically to collect any lever events that have been sampled by the data controller.  These
// are processed chronologically by posting them as data events and changing the behavior status as needed.

- (void)update;
{
    NSData *lickStartData = [self.dataController dataOfType:@"lickStart"];
    NSData *lickEndData = [self.dataController dataOfType:@"lickEnd"];
        
    unsigned short *pStartTimes = (unsigned short *)lickStartData.bytes;
    unsigned short *pEndTimes = (unsigned short *)lickEndData.bytes;
    long numStartTimes = lickStartData.length / sizeof(unsigned short);
    long numEndTimes = lickEndData.length / sizeof(unsigned short);
    if (numStartTimes > 0 && numEndTimes > 0) {                       // process events in chronicological order
        while (numStartTimes > 0 && numEndTimes > 0) {
            if (*pStartTimes < *pEndTimes) {                          // lever up time is older, process first
                [self processLickStart:(long)*pStartTimes++];
                numStartTimes--;
            }
            else {
                long longEndTime = *pEndTimes++;
                [self.dataDoc putEvent:@"lickEndTime" withData:&longEndTime];
               numEndTimes--;
            }
        }
    }
    // At this point, one or neither of starts or ends will have some times remaining to be processed
    while (numStartTimes > 0) {
        [self processLickStart:(long)*pStartTimes++];
        numStartTimes--;
    }
    while (numEndTimes > 0) {
        long longEndTime = *pEndTimes++;
        [self.dataDoc putEvent:@"lickEndTime" withData:&longEndTime];
        numEndTimes--;
    }

    // Check for the run-out of certain time limits
    
    double timeNowS = [LLSystemUtil getTimeS];
    
    // If we run through the acquire period without acquiring, count this trial as ignored.
    if (self.state >= kBehaveStateBlocked && self.state < kBehaveStateReady && kAcquireTimesUp) {
        [self postAcquireTime];
        self.eotCode = kEOTIgnored;
        [self processResponse];
        return;
    }
    // If we've completed the settle time, move to ready state
    if (self.state == kBehaveStateSettle && kSettleTimesUp) {
        [self postAcquireTime];
        self.state = kBehaveStateReady;
    }
    // If we're free running and we've finished the reaction time, force a response
    if (self.state == kBehaveStateReady && kReactTimesUp) {
        [self processResponse];
    }
}

@end
