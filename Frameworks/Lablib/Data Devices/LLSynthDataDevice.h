//
// LLSynthDataDevice.h
// Lablib
//
// Copyright 2005-2026. All rights reserved.
//

#import <Lablib/LLDataDevice.h>
#import <Lablib/LLEyeCalibrator.h>
#import <Lablib/LLSynthDataSettings.h>
#import <Lablib/LLSynthBinocSaccade.h>

#define kLLSynthAIChannels          8
#define kLLSynthAOChannels          4
#define kLLSynthAOPeriodMS          0.1
#define kLLSynthDigitalBits         16
#define kLLSynthAIPeriodMS          5.0
#define kLLSynthDIPeriodMS          1

#ifndef kEyes
typedef enum {kLeftEye, kRightEye} WhichEye;
#define kEyes   (kRightEye + 1)
#endif

#define kLLSynthSpikesKey       @"kLLSynthSpikes"

@interface LLSynthDataDevice : LLDataDevice {
}

@property long leverLatencyMS;
@property long lickLatencyMS;

- (void)doLeverDown;
- (void)doLeverUp;
- (void)doLick;
- (void)keyDown:(CGKeyCode)theCode;
- (void)loadAffineTransforms;
- (void)putSpikesForChannel:(long)channelNum rateHz:(float)rateHz startTimeMS:(long)startMS durationMS:(long)durMS;
- (void)saccadeToEyeTarget:(NSPoint)target;
- (void)setEyeTargetOff;
- (void)setEyeTargetOn:(NSPoint)target;
- (void)setNextSaccadeTimeS:(double)nextTimeS;
- (void)setOffsetDeg:(NSPoint)newOffset;
- (void)setSpikePeriodic;
- (void)setSpikeRandom;
- (void)setSpikeRateHz:(double)rate;
- (void)setSpikeRateHz:(double)rate atTime:(double)changeTimeS;
- (void)setSpikeRateHz:(double)rate atTime:(double)changeTimeS channel:(long)channel;
- (void)setSpikeRateHz:(double)rate channel:(long)activeChannel;
- (void)spikeData;
- (void)updateEyePositions:(double)timeNowS;
- (void)VBLData;

@end
