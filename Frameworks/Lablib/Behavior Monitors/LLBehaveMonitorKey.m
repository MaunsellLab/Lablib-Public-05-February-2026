//
// LLBehaveMonitorKey.m
// Lablib
//
// Copyright 2020-2026 All rights reserved.
//
// Expects a down arrow to indicate ready, and an up arrow in response to the stimulus

#import <Lablib/LLBehaveMonitorKey.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLTaskPlugIn.h>

@interface LLBehaveMonitorKey()

@property long responseCode;
@property double settleStartTimeS;

@end

@implementation LLBehaveMonitorKey : LLBehaveMonitor

- (BOOL)handleKeyDown:(unsigned short)keyCode;
{
    switch (keyCode) {
        case kDownArrowKey:
            if (self.state == kBehaveStateWaitReady) {          // if we were waiting for ready, this is it.
                self.state = kBehaveStateSettle;
                self.settleStartTimeS = self.acquireStartDayTimeS = [LLSystemUtil getTimeS]; // set the settle clock
            }
            [self.dataDoc putEvent:@"keyDown"];
            return YES;
            break;
        case kUpArrowKey:
            if (self.state == kBehaveStateSettle) {
                self.settleStartTimeS = [LLSystemUtil getTimeS];        // reset the settle clock
                if (self.playResettleSounds) {
                    [self.task playSoundNamed:@"failed"];
                }
                self.numResettle = self.numResettle + 1;
            }
            else if (self.state == kBehaveStateReady) {
                self.responseTrialTimeMS = ([LLSystemUtil getTimeS] - [self trialStartDayTimeS]) * 1000; // set response time
                [self processResponse];
            }
            [self.dataDoc putEvent:@"keyUp"];
            return YES;
            break;
        case kLeftArrowKey:
        case kRightArrowKey:
            if (self.state == kBehaveStateReady) {
                self.responseCode = keyCode;
                self.responseTrialTimeMS = ([LLSystemUtil getTimeS] - [self trialStartDayTimeS]) * 1000;
                [self processResponse];
            }
            return YES;
            break;
        default:
            return NO;
            break;
    }
}

- (BOOL)inAnyWindow:(NSArray *)windowArray;
{
    return [self inAnyWindow:windowArray firstWindowIndex:nil];
}

// Check whether response corresponds to any of a set of windows, starting with a specified window and returning the
// first occupied window encountered.  We monitor only the left- or right-arrow keys, and consider ourselves to be
// in a window if the azimuthDeg for that window is negative or positive.
- (BOOL)inAnyWindow:(NSArray *)windowArray firstWindowIndex:(long *)pIndex;
{
    if (self.responseCode >= 0) {
        for (long index = 0; index < windowArray.count; index++) {
            LLEyeWindow *window = windowArray[index];
            if (([window azimuthDeg] <= 0 && self.responseCode == kLeftArrowKey) ||
                                            ([window azimuthDeg] > 0 && self.responseCode == kRightArrowKey)) {
                if (pIndex != nil) {
                    *pIndex = index;
                }
                return YES;
            }
        }
    }
    if (pIndex != nil) {                                            // flag no window
        *pIndex = -1;
    }
    return NO;
}

- (BOOL)inWindow:(LLEyeWindow *)theWindow;
{
    return [self inAnyWindow:[NSArray arrayWithObject:theWindow] firstWindowIndex:nil];
}

- (void)startTrial;
{
    [super startTrial];
    self.responseCode = -1;
    self.state = (self.doFreeRun) ? kBehaveStateReady : kBehaveStateWaitReady;
}

- (void)update;
{
    if (self.state >= kBehaveStateBlocked && self.state < kBehaveStateReady) {
        if ([LLSystemUtil getTimeS] > self.trialStartDayTimeS + self.acquireMS / 1000) {
            self.eotCode = kEOTIgnored;
            [self processResponse];
        }
    }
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
        self.numResettle = MAX(0, self.numResettle);
        [self postAcquireTime];
        self.state = kBehaveStateReady;
    }
    // If we're free running and we've finished the reaction time, force a response
    if (self.state == kBehaveStateReady && kReactTimesUp) {
        [self processResponse];
    }
}

@end
