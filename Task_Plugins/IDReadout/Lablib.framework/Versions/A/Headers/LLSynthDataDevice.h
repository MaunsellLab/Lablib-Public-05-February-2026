//
//  LLSynthDataDevice.h
//  Lablib
//
//  Created by John Maunsell on Monday September 26, 2005.
//  Copyright 2005-2023. All rights reserved.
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
    
@private
    NSAffineTransform   *degToUnits[kEyes];
    NSPoint             eyePosition[kEyes];
    BOOL                eyeTargetPresent;
    double              lastLeverDownTimeS;
    double              lastLeverUpTimeS;
    double              lastSpikeTimeS[kLLSynthDigitalBits];
    long                lastSpontBreakCheckTimeS;
    double              lastSpontDownCheckTimeS;
    double              lastSpontUpCheckTimeS;
    double              leverDownTimeS;
    double              leverUpTimeS;
    double              nextLeverTimeS;
    double              nextRateTimeS[kLLSynthDigitalBits];
    double              nextSaccadeTimeS;
    double              nextSampleTimeS;
    double              nextSpikeRateHz[kLLSynthDigitalBits];
    double              nextSpikeTimeS[kLLSynthDigitalBits];    // next time for periodic spike
    double              nextVBLTimeS;                           // next time for a vertical blank timestamp
    NSPoint             offsetDeg;
    double              spikeRateHz[kLLSynthDigitalBits];
    LLSynthDataSettings *synthSettings;
    double              timestampRefS;
    NSAffineTransformStruct transform[kEyes];
}

@property long leverLatencyMS;
@property long lickLatencyMS;

- (void)doLeverDown;
- (void)doLeverUp;
- (void)doLick;
- (void)loadAffineTransforms;
- (void)putSpikesForChannel:(long)channelNum rateHz:(float)rateHz startTimeMS:(long)startMS durationMS:(long)durMS;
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
