//
// LLPulseProfile.m
//  
// This class supports the specification of microstimulation pulses
//
// Copyright 2018-2026 All rights reserved.

#import <Lablib/LLPulseProfile.h>

@implementation LLPulseProfile

+ (LLPulseProfile *)profileWithPowerMW:(float)powerMW durationMS:(float)durMS delayMS:(float)delayMS;
{
    LLPulseProfile *profile = [[LLPulseProfile alloc] init];
    profile.pulsePowerMW = powerMW;
    profile.pulseDurationMS = durMS;
    profile.preDelayMS = delayMS;
    return profile;
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        _startPowerMW = 0.0;
        _preDelayMS =  _preRampMS = _preDurationMS = _prePowerMW = _endRampMS = _endPowerMW = 0.0;
        _pulseRampMS = _pulseDurationMS = _pulsePowerMW = _postRampMS = _postDurationMS = _postPowerMW = 0.0;
    }
    return self;
}

- (float)totalDurationMS;
{
    return self.preDelayMS + self.preRampMS + self.preDurationMS + self.pulseRampMS + self.pulseDurationMS +
                    self.postRampMS + self.postDurationMS + self.endRampMS;
}

- (void)zeroAll;            // set the value of every parameter to zero.
{
    self.startPowerMW = 0.0;
    self.preDelayMS =  self.preRampMS = self.preDurationMS = self.prePowerMW = self.endRampMS = self.endPowerMW = 0.0;
    self.pulseRampMS = self.pulseDurationMS = self.pulsePowerMW = self.postRampMS = self.postDurationMS = 0.0;
    self.postPowerMW = 0.0;
}

@end
