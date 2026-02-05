//
// LLBehaveMonitorLever.m
// Lablib
//
// Copyright 2020-2026 All rights reserved.
//

#import <Lablib/LLBehaveMonitorLever.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLTaskPlugIn.h>

@interface LLBehaveMonitorLever()

@property BOOL leverIsDown;
@property double settleStartTimeS;
@end

@implementation LLBehaveMonitorLever : LLBehaveMonitor

// Process the occurrence of a single lever down event

- (void)processLeverDown:(long)leverDownTime;
{
    [self.dataDoc putEvent:@"leverDownTime" withData:&leverDownTime];
    [self.dataDoc putEvent:@"leverDown"];
    self.leverIsDown = YES;
    if (leverDownTime == 0) {                                         // zero time means lever was down at trial start
        if (self.doFreeRun) {
            self.state = kBehaveStateReady;
        }
        else if (self.waitIfBlocked) {
            self.state = kBehaveStateBlocked;
            [self.dataDoc putEvent:@"blocked"];
        }
        else {
            self.state = kBehaveStateSettle;
            self.settleStartTimeS = [LLSystemUtil getTimeS];
        }
    }
    else {                                                          // lever down at other times
        if (self.state == kBehaveStateWaitReady) {
            self.state = kBehaveStateSettle;                        // return to settle state
            self.settleStartTimeS = [LLSystemUtil getTimeS];
        }
    }
}

// Process the occurrence of a single lever up event

- (void)processLeverUp:(long)leverUpTime;
{
    [self.dataDoc putEvent:@"leverUpTime" withData:&leverUpTime];
    [self.dataDoc putEvent:@"leverUp"];
    self.leverIsDown = NO;
    if (leverUpTime == 0) {                                         // zero time means lever was up at trial start
        if (self.doFreeRun) {
            self.state = kBehaveStateReady;
        }
        else {
            self.state = kBehaveStateWaitReady;
        }
    }
    else {                                                          // lever up at other times
        if (self.state == kBehaveStateSettle) {
            self.state = kBehaveStateWaitReady;                     // return to wait ready state
            self.numResettle = self.numResettle + 1;
            if (self.playResettleSounds) {
                [self.task playSoundNamed:@"failed"];
            }
        }
        if (self.state == kBehaveStateReady) {
            self.responseTrialTimeMS = leverUpTime;                 // set response time
            [self processResponse];
        }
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
    else if (self.leverIsDown) {
        [self.dataDoc putEvent:@"leverDown"];
        if (self.waitIfBlocked) {
            self.state = kBehaveStateBlocked;
        }
        else {
            self.state = kBehaveStateSettle;
            self.settleStartTimeS = self.acquireStartDayTimeS = [LLSystemUtil getTimeS]; // set the settle clock
        }
    }
    else {
        self.state = kBehaveStateWaitReady;
        [self.dataDoc putEvent:@"leverUp"];
    }
}

// Update is called periodically to collect any lever events that have been sampled by the data controller.  These
// are processed chronologically by posting them as data events and changing the behavior status as needed.
- (void)update;
{
    NSData *leverUpData = [self.dataController dataOfType:@"leverUp"];
    NSData *leverDownData = [self.dataController dataOfType:@"leverDown"];

    unsigned short *pUpTimes = (unsigned short *)leverUpData.bytes;
    unsigned short *pDownTimes = (unsigned short *)leverDownData.bytes;
    long numUpTimes = leverUpData.length / sizeof(unsigned short);
    long numDownTimes = leverDownData.length / sizeof(unsigned short);
    while (numUpTimes > 0 && numDownTimes > 0) {
        if (*pUpTimes < *pDownTimes) {                          // lever up time is older, process first
            [self processLeverUp:(long)*pUpTimes++];
            numUpTimes--;
        }
        else {
            [self processLeverDown:(long)*pDownTimes++];
            numDownTimes--;
        }
    }
    // At this point, one or neither of ups and downs will have some times remaining to be processed
    while (numUpTimes > 0) {
        [self processLeverUp:(long)*pUpTimes++];
        numUpTimes--;
    }
    while (numDownTimes > 0) {
        [self processLeverDown:(long)*pDownTimes++];
        numDownTimes--;
    }
    // Check for the run-out of certain time limits
    // If we run through the acquire period without acquiring, count this trial as ignored.
    double timeNowS = [LLSystemUtil getTimeS];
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
