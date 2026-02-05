/*
 *  RF.h
 *  Experiment
 *
 *  Copyright 2004-2026 All rights reserved.
 *
 */

#ifndef RF_h
#define RF_h

@import AppKit;

typedef NS_ENUM(unsigned int, RFChannel) {kLeverChannel = 0, kVBLChannel, kFirstSpikeChannel};
typedef NS_ENUM(long, RFStimulus) {kBarStimulus = 0, kGaborStimulus, kDotsStimulus, kPlaidStimulus, kStimTypes};
typedef NS_ENUM(unsigned int, RFBehavior) {kBehaviorAlways = 0, kBehaviorRunning, kBehaviorFixating};
typedef NS_ENUM(unsigned int, RFCoordinate) {kAzimuthElevation = 0, kEccentricityAngle};

#define     kLeverBit           (0x0001 << kLeverChannel)
#define     kRewardBit          0x0001
#define     kSpikeChannels      2
#define     kAIPeriodMS     5
#define     kSamplePeriodS      (kAIPeriodMS / 1000.0)
#define     kTimestampTickMS    1
#define     kMaxLevels          8

#define kRFAcquireMSKey             @"RFAcquireMS"
#define kRFDisplayModeKey           @"RFDisplayMode"
#define kRFDisplayUnitsKey          @"RFDisplayUnits"
#define kRFDoFixateKey              @"RFDoFixate"
#define kRFDoGridKey                @"RFDoGrid"
#define kRFErrorTimeoutMSKey        @"RFErrorTimeoutMS"
#define kRFFixateMSKey              @"RFFixateMS"
#define kRFFixSpotAzimuthDegKey     @"RFFixSpotAzimuthDeg"
#define kRFFixSpotElevationDegKey   @"RFFixSpotElevationDeg"
#define kRFFixSpotRadiusDegKey      @"RFFixSpotRadiusDeg"
#define kRFFixWindowWidthDegKey     @"RFFixWindowWidthDeg"
#define kRFGridSpacingDegKey        @"RFGridSpacingDeg"
#define kRFIntertrialMSKey          @"RFIntertrialMS"
#define kRFMissTimeoutMSKey         @"RFMissTimeoutMS"
#define kRFPreStimMinMSKey          @"RFPreStimMinMS"
#define kRFReverseGaborDirKey       @"RFReverseGaborDir"
#define kRFRewardMSKey              @"RFRewardMS"
#define kRFStimTypeKey              @"RFStimType"
#define kRFTaskStatusKey            @"RFTaskStatus"

// Stimulus Settings
#define kRFDoGridKey                @"RFDoGrid"
#define kRFDoMouseGateKey           @"RFDoMouseGate"
#define kRFOrientationStepDegKey    @"RFOrientationStepDeg"
#define kRFSizeFactorKey            @"RFSizeFactor"
#define kRFWidthFactorKey           @"RFWidthFactor"

typedef struct {
    long    stimulusType;
} TrialDesc;

typedef struct {
    long    levels;                // number of active stimulus levels
    float   maxValue;            // maximum stimulus value
    float   factor;                // factor between values
} StimParams;

typedef struct {
    float   azimuthDeg;    
    float   elevationDeg;
} StimCenter;

#ifndef    NoGlobals

#import "RFMapStimuli.h"
//@class RFMapStimuli;
#import "RFMap.h"

extern BOOL                    resetFlag;
extern RFMapStimuli            *stimuli;
extern RFMap                   *task;

// Preferences keys

extern NSString *RFDoDataDirectoryKey;

// Behavior setting keys

extern NSString *maxFixateMSKey;

// Stimulus setting keys

extern NSString *barContrastPCKey;
extern NSString *barKdlThetaDegKey;
extern NSString *barKdlPhiDegKey;
extern NSString *barLengthDegKey;
extern NSString *barOrientationDegKey;
extern NSString *barWidthDegKey;

extern NSString *gaborContrastKey;
extern NSString *gaborOrientationDegKey;
extern NSString *gaborKdlPhiDegKey;
extern NSString *gaborKdlThetaDegKey;
extern NSString *gaborRadiusDegKey;
extern NSString *gaborSigmaDegKey;
extern NSString *gaborSpatialFreqCPDKey;
extern NSString *gaborSpatialPhaseDegKey;
extern NSString *gaborTemporalFreqHzKey;
extern NSString *gaborTemporalPhaseDegKey;

#endif  /* NoGlobals */
#endif /* RF_h */
