//
// LLDataDevice.h 
// Lablib
//
// Copyright 2005-2026. All rights reserved.
//

#ifndef _LLDataDevice_
#define _LLDataDevice_

#import <Lablib/LLNoiseProfile.h>
#import <Lablib/LLPowerCalibrator.h>
#import <Lablib/LLPulseProfile.h>
#import <Lablib/LLSockets.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLVisualStimController.h>
#import <Lablib/LLPulseTrain.h>
#import <Lablib/LLOptoTrain.h>

typedef NS_ENUM(unsigned int, TaskType) {
    kNoType,
    kAnalogOutputType,
    kAnalogInputType,
    kDigitalOutputType,
    kDigitalInputType,
    kCounterOutputType,
    kCounterInputType,
    kSampledInputType,
    kKnownTypes
};

typedef NS_ENUM(unsigned short, ShutterState) {kShutterClosed = 0, kShutterOpen};
typedef NS_ENUM(long, GateTimer) {kDiodeGateTimer = 2, kLeverGateTimer = 3};
typedef NS_ENUM(long, GateVoltage) {kGateLow = 1, kGateHigh = 2};

// LLDataDevice services
#define kAIScan         (0x1 << 0)
#define kAOScan         (0x1 << 1)
#define kDIScan         (0x1 << 2)
#define kDOScan         (0x1 << 3)
#define kDIAsync        (0x1 << 4)
#define kDOAsync        (0x1 << 5)
#define kConfigure      (0x1 << 6)

#define kAllServices    0x7f
#define kDigitalOutDefaultRateHz   20000.0
#define kMaxAOChannels  4
#define kMaxChannels    16
#define kAOPairChannels 2

typedef struct {
    uint16 code;
    uint16 data;
} OutputPair;

// We need a forward declaration of LLDataDeviceController, because it references LLDataDevice in its header
@class LLDataDeviceController;

@interface LLDataDevice : NSObject {
    
    double              AORateHz;
    long                enabledAIChannels;
    long                enabledAOChannels;
    long                enabledDIChannels;
    LLPowerCalibrator   *powerCalibrators[kMaxAOChannels];
}

@property (retain) NSMutableArray *AIData;
@property (retain) NSMutableArray *AIPeriodMS;
@property NSMutableArray *AOCalibrators;
@property (retain) NSMutableArray *AOPeriodMS;
@property (strong) NSData *AOScanData;
@property (retain) LLDataDeviceController *controller;
@property BOOL dataEnabled;
@property (retain) NSLock *dataLock;
@property (nonatomic) BOOL deviceEnabled;
@property short deviceIndex;
@property BOOL devicePresent;
@property BOOL deviceStarted;
@property (retain) NSMutableArray *DIData;
@property (nonatomic) unsigned long digitalInputBits;
@property (nonatomic) unsigned long digitalOutputBits;
@property double digitalOutRateHz;
@property (retain) NSMutableArray *DIPeriodMS;
@property (retain) NSString *name;
@property long numDeviceAIChannels;
@property long numDeviceAOChannels;
@property long numDeviceDIChannels;
@property int numSamples;
@property int samplesPerChannel;

@property short services;
@property (retain) LLSockets *socket;
@property (readonly) BOOL shouldCreateAnotherDevice;
@property (retain) LLVisualStimController *visualStimController;

- (float)AIPeriodMSForChannel:(long)channel;
- (float)AOPeriodMSForChannel:(long)channel;
- (void)configure;
- (NSArray *)deviceAIData;
- (NSArray *)deviceDIData;
- (unsigned long)digitalInputBits;
- (void)digitalOutputBits:(unsigned long)bits;
- (void)digitalOutputBitsOff:(unsigned long)bits;
- (void)digitalOutputBitsOn:(unsigned long)bits;
- (void)digitalOutputPairs:(OutputPair *)pairBuffer count:(unsigned short)numPairs;
- (float)DIPeriodMSForChannel:(long)channel;
- (void)disableAIChannels:(NSNumber *)bitPattern;
- (void)disableData;
- (void)disableDevice;
- (void)enableAIChannel:(unsigned long)channel;
- (long)enabledAIChannels;
- (void)enableAIChannels:(NSNumber *)bitPattern;
- (void)enableData;
- (void)enableDevice;
- (void)enableDIChannel:(unsigned long)channel;
- (long)enabledDIChannels;
- (void)enableDIChannels:(NSNumber *)bitPattern;
- (void)initDataAndDefaultAIPeriodMS:(double)defSampleMS defaultDIMS:(double)defDIMS defaultAOPeriodMS:(double)defAOMS;
- (BOOL)logEntry:(NSString *)entryString;
- (void)rewardMS:(long)rewardMS;
- (void)saveConfiguration;
- (BOOL)setAIPeriodMS:(float)newPeriodMS channel:(long)channel;
- (void)setAOChannel:(long)channel powerTo:(float)powerMW;
- (BOOL)setAOPeriodMS:(float)newPeriodMS channel:(long)channel;
- (void)setAOPowerToMinimum;
- (void)setAOPowerToMinimumForChannel:(long)channel;
- (BOOL)setDIPeriodMS:(float)newPeriodMS channel:(long)channel;
- (BOOL)setDITicksPerMS:(long)ticksPerMS channel:(long)channel;
- (void)setEnabledAIChannels:(long)newChannels;
- (void)setEnabledDIChannels:(long)newChannels;
- (BOOL)setTimer:(long)timerChannel state:(long)timerState;
- (void)setupAONoise:(LLNoiseProfile *)profile channel:(long)channel meanPowerMW:(float)meanPowerMW
                                pulseContrast:(float)pulseContrast outputRateHz:(float)outputRateHz;
- (void)setupAOPulse0:(LLPulseProfile *)pulse0 pulse1:(LLPulseProfile *)pulse1;
- (void)setupAOOptoTrain:(OptoTrainData)optoTrain channel:(long)channel outputRateHz:(float)outputRateHz;
- (void)setupAOTrain:(PulseTrainData *)pTrain;
- (void)shutter:(ShutterState)state;
- (void)startDevice;
- (BOOL)startScanOfType:(TaskType)type;
- (BOOL)startScanOfType:(TaskType)type allowExtTrigger:(BOOL)allowExtTrigger;
- (void)stopDevice;
- (BOOL)stopScanOfType:(TaskType)type;
- (void)terminate;
- (BOOL)testPhotodiode;
- (void)updateAOCalibrationForChannel:(long)channel;

@end

#endif // _LLDataDevice_
