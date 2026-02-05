/*
 *  LLAOScanDeviceOLD.h
 *  Lablib
 *  
 *  Protocol specifying required methods for scanned analog output.
 *
 *  Created by John Maunsell on August 26, 2021
 *  Copyright 2021-2021. All rights reserved.
 */

@import AppKit;
#import <Lablib/LLNoiseProfile.h>
#import <Lablib/LLPulseProfile.h>
#import <Lablib/LLVisualStimController.h>

#define kNumAOChannels      4

@protocol LLAOScanDeviceOLD <NSObject>

@property NSMutableArray *AOCalibrators;
@property (retain) NSMutableArray *AOData;
@property (retain) NSMutableArray *AOPeriodMS;
@property long numDeviceAOChannels;

- (float)AOPeriodMSForChannel:(long)channel;
- (void)configureAOScan:(long)channel profile:(LLNoiseProfile *)profile meanPowerMW:(float)meanPowerMW
                                pulseContrast:(float)pulseContrast outputRateHz:(float)outputRateHz;
- (void)pairedAOPulsesWithChannel0:(LLPulseProfile *)pulse0 channel1:(LLPulseProfile *)pulse1;
- (void)pairedAOPulsesWithPulse0MW:(float)pulse0MW duration0MS:(long)dur0MS delay0MS:(long)delay0MS
                                pulse1MW:(float)pulse1MW duration1MS:(long)dur1MS delay1MS:(long)delay1MS;
//- (id)pairedPulsesWithChannel0:(LLPulseProfile *)pulse0 channel1:(LLPulseProfile *)pulse1;
- (id)pairedPulsesWithChannel0:(LLPulseProfile *)pulse0 channel1:(LLPulseProfile *)pulse1 autoStart:(BOOL)autoStart
        digitalTrigger:(BOOL)digitalTrigger;
- (id)pairedPulsesWithPulse0MW:(float)pulse0MW duration0MS:(long)dur0MS pulse1MW:(float)pulse1MW
        duration1MS:(long)dur1MS;
- (id)pairedPulsesWithPulse0MW:(float)pulse0MW duration0MS:(long)dur0MS pulse1MW:(float)pulse1MW
        duration1MS:(long)dur1MS delay1MS:(long)delay1MS;
- (id)pairedPulsesWithPulse0MW:(float)pulse0MW duration0MS:(long)dur0MS pulse1MW:(float)pulse1MW
        duration1MS:(long)dur1MS autoStart:(BOOL)autoStart digitalTrigger:(BOOL)digitalTrigger;
- (id)pairedPulsesWithPulse0MW:(float)pulse0MW duration0MS:(long)dur0MS pulse1MW:(float)pulse1MW
        duration1MS:(long)dur1MS delay1MS:(long)delay1MS autoStart:(BOOL)autoStart digitalTrigger:(BOOL)digitalTrigger;
- (id)pairedPulsesWithPulse0MW:(float)pulse0MW duration0MS:(long)dur0MS delay0MS:(long)delay0MS pulse1MW:(float)pulse1MW
        duration1MS:(long)dur1MS delay1MS:(long)delay1MS;
- (id)pairedPulsesWithPulse0MW:(float)pulse0MW duration0MS:(long)dur0MS delay0MS:(long)delay0MS pulse1MW:(float)pulse1MW
        duration1MS:(long)dur1MS delay1MS:(long)delay1MS autoStart:(BOOL)autoStart digitalTrigger:(BOOL)digitalTrigger;
- (BOOL)setAOPeriodMS:(float)newPeriodMS channel:(long)channel;
- (void)setAOPowerToMinimum;
- (void)setAOPowerToMinimumForChannel:(long)channel;
- (void)setChannel:(long)channel powerTo:(float)powerMW;

@end
