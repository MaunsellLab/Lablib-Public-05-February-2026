//
// LLBehaveMonitor.m
// Lablib
//
// Copyright 2020-2026 All rights reserved.
//
/*
 
 trialStartDayTimeS -- time of day when the trial (and lab IO time base) starts; reference for TrialTime entries
 acquireStartDayTimeS -- time of day when the aquistion period began.  Starts after any blocked time
 prestimStartDayTimeS -- time of day when the prestimulus period starts. Typically shortly after acquistion
 targetOnDayTimeS -- time of day when the stimulus was presented.
 
 diodeTrialTimeMS -- time diode was trigger, referenced to trialStartDayTimeS;
 responseTrialTimeMS -- time of response, referenced to trialStartDayTimeS;
 
 reactTimeMS -- reaction time on this trial (response time - target time), can be negative for early trials

 acquireMS -- length of time subject has to acquire
 settleMS -- period animal must withhold responses to get to ready state
 diodeDelayMS -- delay from photodiode to onset (diodeTrialTimeMS) of response target
 prestimTimeMS -- (anticipated) delay on this trial from prestimStartDayTimeS to the start of the response target
 tooFastMS -- earliest allowed response after target onset
 reactMS -- reaction time limit
 
 */

#import <Lablib/LLBehaveMonitor.h>
#import <Lablib/LLSounds.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLTaskPlugIn.h>

#define kUsePhotoDiode          [[NSUserDefaults standardUserDefaults] boolForKey:@"LLUsePhotodiode"]

@interface LLBehaveMonitor()

@property double prestimStartDayTimeS;                      // time of day prestim started on current trial
@property (assign, nonatomic) BOOL warned;

@end

@implementation LLBehaveMonitor

- (instancetype)initWithTask:(LLTaskPlugIn *)theTask;
{
    if ((self = [super init]) != nil) {
        _task = theTask;
        _diodeDelayMS = [theTask.stimController delayForElevationDeg:0.0];
        _dataDoc = theTask.dataDoc;
        _dataController = theTask.dataController;
        _state = kBehaveStateIntertrial;                           // start in baseline state
        _warned = NO;
        
        
        
        _ignoreDiode = NO;
        
        
    }
    return self;
}

// On trials with early releases, we won't have photodiode or target on signal to use for calculating the
// reaction time.  On those trials, we measure the response time relative to the start of the prestim period,
// and compute a (negative) reaction time by factoring in the anticipated time for the target onset.

- (void)markPrestimStart;
{
    self.prestimStartDayTimeS = [LLSystemUtil getTimeS];
    self.prestimStartTrialTimeMS = (self.prestimStartDayTimeS - self.trialStartDayTimeS) * 1000;
}

- (void)markTargetOn;
{
    if (self.targetOnDayTimeS < 0) {                        // only count the first target on time
        self.targetOnDayTimeS = [LLSystemUtil getTimeS];
    }
}

- (void)postAcquireTime;
{
    if (self.acquireStartDayTimeS > 0) {
        float acquireTimeS = [LLSystemUtil getTimeS] - self.acquireStartDayTimeS - self.settleMS / 1000.0;
        [self.dataDoc putEvent:@"acquireTimeS" withData:&acquireTimeS];
    }
}

// processResponse can be called in many circumstances, including:
// 1) if aquireTimeMS runs out (_state == kBehaveStateIgnored)
// 2) if the animal makes a response after pre-response period is up (self.responseTrialTimeMS >= 0)
// 3) if reaction time expires.
- (void)processResponse;
{
    BOOL logBehaviors = [[NSUserDefaults standardUserDefaults] boolForKey:kLogBehaviorsKey];
    // All outcomes end up with the behave state done
    if (logBehaviors) {
        NSLog(@"LLBehaveMonitor:processResponse transition to kBehaveStateDone");
    }
    // During free running trials are always correct
    if (self.doFreeRun) {
        self.reactTimeMS = self.reactMS;                        // in free run we set a fixed (false) RT
        self.eotCode = kEOTCorrect;
        _state = kBehaveStateDone;                              // always return to baseline state
        return;
    }
    // Failed to acquire within acquireMS
    if (self.eotCode == kEOTIgnored) {
        _state = kBehaveStateDone;                              // always return to baseline state
        return;
    }
    // Failed to respond within the response time window
    if (self.responseTrialTimeMS < 0) {
        self.eotCode = kEOTFailed;
        self.reactTimeMS = 100000;
        _state = kBehaveStateDone;                              // always return to baseline state
        return;
    }
    // No target registered -- an early response, with a negative RT
    if ((self.useDiode && self.diodeTrialTimeMS < 0 && !self.ignoreDiode) || (!self.useDiode && self.targetOnDayTimeS < 0)) {
        // Never got to the start of the prestim period -- a break
        if (self.prestimStartDayTimeS < 0) {
            if (logBehaviors) {
                NSLog(@"LLBehaveMonitor:processResponse response before prestimTime registered");
            }
            self.eotCode = kEOTBroke;
            self.reactTimeMS = self.prestimTimeMS; // Record time from the start of the trial
        }
        else {
            double timeNowS = [LLSystemUtil getTimeS];
            if (self.targetOnDayTimeS > 0) {    // using diode, but no diode detected, yet target onset has been posted
                self.reactTimeMS = (timeNowS - self.targetOnDayTimeS) * 1000.0;
            }
            else {
                self.reactTimeMS = (timeNowS - self.prestimStartDayTimeS) * 1000.0 - self.prestimTimeMS;
            }
            self.eotCode = kEOTWrong;
            if (logBehaviors) {
                NSLog(@"LLBehaveMonitor:processResponse response before targetOn time registered");
            }
        }
        _state = kBehaveStateDone;                              // always return to baseline state
        return;
    }
    
    // If we reach here (without hitting a return) the target was presented and response was made.
    // Compute the reaction time and decide whether it was too fast.  If we have a photodiode time, use that
    // directly because it will be more accurate than stimulusOnDataTimeS.
     
    if (self.useDiode && !self.ignoreDiode) {
        self.reactTimeMS = self.responseTrialTimeMS - self.diodeTrialTimeMS - self.diodeDelayMS;
    }
    else {
        self.reactTimeMS = self.responseTrialTimeMS - (self.targetOnDayTimeS - self.trialStartDayTimeS) * 1000.0;
    }
    if (self.reactTimeMS < self.tooFastMS) {
        self.eotCode = kEOTWrong;
    }
    else if (self.reactTimeMS <= self.reactMS) {
        self.eotCode = kEOTCorrect;
    }
    else {
        self.eotCode = kEOTFailed;
    }
    _state = kBehaveStateDone;                              // always return to baseline state
}

- (void)startTrial;
{
    if (self.acquireMS < self.settleMS) {
        if (!self.warned) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLBehaveMonitor" informativeText:
             @"Settle time cannot be reached because it is longer than acquire time. \
Please make adjustments. (This warning will not repeat.)"];
            self.warned = YES;
        }
    }
    else {
        self.warned = NO;                                              // reset in case we need to warn again
    }
    self.diodeTrialTimeMS = self.prestimStartDayTimeS = self.responseTrialTimeMS = self.targetOnDayTimeS = -1.0;
    self.acquireStartDayTimeS = -1.0;
    self.numResettle = 0;
    self.trialStartDayTimeS = [LLSystemUtil getTimeS];              // save time data events started
    self.useDiode = kUsePhotoDiode;
    self.eotCode = kEOTTypes;
}

- (void)update;
{
}

@end
