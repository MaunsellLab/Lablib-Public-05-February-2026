//
//  LLNIDAQ.h
//  Lablib
//
//  Created by John Maunsell on 3/13/17.
//  Copyright 2017-2021. All rights reserved.
//

#import <Lablib/LLDataDevice.h>
#import <Lablib/LLSockets.h>
#import <Lablib/LLNIDAQTask.h>
#import <Lablib/LLNoiseProfile.h>
#import <Lablib/LLPowerCalibrator.h>
#import <Lablib/LLPulseProfile.h>
#import <Lablib/LLVisualStimController.h>

#define kAOChannels 2

@interface LLNIDAQ : LLDataDevice {

    LLNIDAQTask             *analogOutput;
    NSLock                  *deviceLock;
    NSString                *deviceName;
    LLNIDAQTask             *digitalOutput;
    BOOL                    doControlShutter;
    LLPowerCalibrator       *calibrator[kAOChannels];
}

@property (strong) LLSockets *socket;

- (long)delayForElevationDeg:(float)elevationDeg stimController:(LLVisualStimController *)stimController;
- (id)initWithSocket:(LLSockets *)theSocket;
- (instancetype)initWithSocket:(LLSockets *)theSocket calibrationFileName:(NSString *)fileName;
- (short)inputDigitalValue;
- (BOOL)isDone:(LLNIDAQTask *)theTask;
- (BOOL)loadCalibration:(short)channel url:(NSURL *)url;
- (BOOL)logEntry:(NSString *)entryString;
- (float)maximumMWForChannel:(long)channel;
- (float)minimumMWForChannel:(long)channel;
- (id)pairedPulsesWithChannel0:(LLPulseProfile *)pulse0 channel1:(LLPulseProfile *)pulse1;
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
- (void)setChannel:(long)channel powerTo:(float)powerMW;
- (void)setPowerToMinimum;
- (void)setPowerToMinimumForChannel:(long)channel;
- (void)showWindow:(id)sender;
- (BOOL)start:(LLNIDAQTask *)theTask;
- (BOOL)stop:(LLNIDAQTask *)theTask;
- (id)taskUsingNoiseProfile:(LLNoiseProfile *)profile meanPowerMW:(float)meanPowerMW;
- (id)taskUsingNoiseProfile:(LLNoiseProfile *)profile meanPowerMW:(float)meanPowerMW pulseContrast:(float)pulseContrast;
- (id)taskUsingNoiseProfile:(LLNoiseProfile *)profile meanPowerMW:(float)meanPowerMW
                                                pulseContrast:(float)pulseContrast outputRateHz:(float)outputRateHz;
@end
