//
//  LLPulseProfile.h
//  Lablib
//
//  This class supports the specification of microstimulation pulses
//
//  Created by John Maunsell on March 17, 2018
//  Copyright 2018-2023. All rights reserved.

@import AppKit;

@interface LLPulseProfile : NSObject {

}

@property float startPowerMW;           // power at the onset of the pulse profile

@property float preDelayMS;             // delay from onset to start of pre-ramp
@property float preRampMS;              // duration of ramp up to the pre-pedestal
@property float preDurationMS;          // duration of the pre-pedestal
@property float prePowerMW;             // power of the pre-pedestal

@property float pulseRampMS;            // duration of ramp from pre-pedestal to pulse
@property float pulseDurationMS;        // duration of pulse
@property float pulsePowerMW;           // power of the pulse

@property float postRampMS;             // duration of ramp to post-pedestal
@property float postDurationMS;         // duration of ramp to post-pedestal
@property float postPowerMW;            // power of post-pedestal

@property float endRampMS;              // duration of ramp from post-pedestal to end
@property float endPowerMW;             // power at the end of the pulse profile

+ (LLPulseProfile *)profileWithPowerMW:(float)powerMW durationMS:(float)durMS delayMS:(float)delayMS;
- (float)totalDurationMS;
- (void)zeroAll;

@end
