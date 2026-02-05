//
//  LLBehaveStates.h
//  Lablib
//
//  Created by John Maunsell on 1/3/21.

#ifndef LLBehaveStates_h
#define LLBehaveStates_h

typedef enum {kBehaveStateIntertrial, kBehaveStateIgnored, kBehaveStateBlocked, kBehaveStateWaitReady,
    kBehaveStateSettle, kBehaveStateReady, kBehaveStateDone} BehaveStates;

#define kAcquireTimesUp (timeNowS - self.acquireMS / 1000.0 > self.trialStartDayTimeS)
#define kReactTimesUp  (self.targetOnDayTimeS > 0 && (timeNowS - self.targetOnDayTimeS > self.reactMS / 1000.0))
#define kSettleTimesUp  (timeNowS - self.settleStartTimeS > self.settleMS / 1000.0)
#define kTooFastTimesUp  (self.targetOnDayTimeS > 0 && (timeNowS - self.targetOnDayTimeS > self.tooFastMS / 1000.0))

enum {kLeftArrowKey = 123, kRightArrowKey, kDownArrowKey, kUpArrowKey};


#endif /* LLBehaveStates_h */
