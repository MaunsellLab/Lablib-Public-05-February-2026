/*
 *  OP.h
 *  OptiPulse
 *
 *  Copyright (c) 2006-2020 All rights reserved.
 *
 */

#import <AppKit/AppKit.h>
#import <Lablib/Lablib.h>

#define kPI             (atan(1) * 4)
#define k2PI            (atan(1) * 4 * 2)
#define kRadiansPerDeg  (kPI / 180.0)
#define kDegPerRadian   (180.0 / kPI)

#define kLaserBit       0x0008
#define kLeverBit       0x0002
#define kMaxStim        12
#define kMaxDelays      6                       // NB: Index 0 is reserved for no optical stimulus: 5 real delays
                                                // The following should be changed to be unique for each application

typedef NS_ENUM(long, StimType) {kGaborType, kLEDType, kDelayType, kStimTypes};

enum {kLinear = 0, kLogarithmic};
enum {kLeftArrowKey = 123, kRightArrowKey, kDownArrowKey, kUpArrowKey};
enum {  kFixOnDigitOutCode = 0x0010,
    kFixateDigitOutCode = 0x0020,
    kStimulusOnDigitOutCode = 0x0030,
    kStimulusOffDigitOutCode = 0x0040,
    kSaccadeDigitOutCode = 0x0050,
    kTrialEndDigitOutCode = 0x0060,
    kTrialStartDigitOutCode = 0x0090};

typedef struct TrialDesc {                          // description of one trial
    long    visualStimType;
    long    visualStimIndex;
    float   visualStimValue;
    long    visualDurMS;
    long    visualRampDurMS;
    long    gaborStartFrame;
    long    gaborRampEndFrame;
    long    gaborEndFrame;
    long    stimEndFrame;
    long    delayIndex;                             // index of delay value
    long    delayMS;                                // delay relative to visual stimulius
    long    pulseDurMS;
    long    delayLEDFromTriggerMS;                  // delay after NIDAQ trigger
    long    delayOptoFromTriggerMS;                 // delay after NIDAQ trigger
    float   powerMW;
    long    preStimMS;
    BOOL    syntheticData;                          // synthetic digital input (fake mouse)
    BOOL    syntheticDigitalOutput;                 // synthetic digital output (no lab hardware)
} TrialDesc;

typedef struct BlockStatus {
    long    delaysMS[kMaxDelays];                   // list of the delay values
    long    numDelays;                              // num delay values active
    long    visualStimType;                         // type of visual stimulus (Gabor/LED)
    long    numVisualStim;                          // number of visual stimulus levels active
    float   stimValues[kMaxStim];                   // list of the contrast values
    long    numRepsEachValue[kMaxStim];             // num reps of each change
    long    repsRemainingEachValue[kMaxStim][kMaxDelays]; // num changes remaining;
    long    repsDoneThisBlock;                      // num trials done in this block
    long    repsPerBlock;                           // num of reps in a block
    long    blocksDone;                             // number of blocks completed
    long    blockLimit;                             // number of blocks before stopping
} BlockStatus;

// parameters set in the Stimulus dialog

typedef struct StimSetting {
    long    stimDurMS;
    long    stimOnTimeMS;
    float   eccentricityDeg;
    float   polarAngleDeg;
    float   driftDirectionDeg;
    float   powerMW;
    long    powers;
    long    powerScale;
    float   maxPowerMW;
    float   minPowerMW;
} StimSetting;

#define kOPSavedDate                @"OPSavedDate"

#ifndef    NoGlobals

#define kKNAO0CalibrationKey        @"KNAO0Calibration"
#define kKNAO1CalibrationKey        @"KNAO1Calibration"
#define kOPTaskStatusKey            @"OPTaskStatus"

// Behavior settings dialog

#define kOPAcquireMSKey             @"OPAcquireMS"
#define kOPBlockLimitKey            @"OPBlockLimit"
#define kOPConseqRewardLimit        @"OPConseqRewardLimit"
#define kOPDoFreeRunKey             @"OPDoFreeRun"
#define kOPDoSoundsKey              @"OPDoSounds"
#define kOPErrorTimeoutMS           @"OPErrorTimeoutMS"
#define kOPIntertrialMS             @"OPIntertrialMS"
#define kOPIntertrialMSKey          @"OPIntertrialMS"
#define kOPIntertrialJitterPCKey    @"OPIntertrialJitterPC"
#define kOPRewardedTimeMSKey        @"OPRewardedTimeMS"
#define kOPRewardULKey              @"OPRewardUL"
#define kOPRespLimitMSKey           @"OPRespLimitMS"
#define kOPSubjectNumberKey         @"OPSubjectNumber"
#define kOPTooFastMSKey             @"OPTooFastMS"
#define kOPWaitIfBlockedKey         @"OPWaitIfBlocked"
#define kOPMinRunTimeS              @"OPMinRunTime"
#define kOPTotalRunTimeS            @"OPTotalRunTime"

// Stimulus settings dialog for visual stimulus

#define kOPContrastsKey         @"OPContrasts"
#define kOPContrastScaleKey     @"OPContrastScale"
#define kOPGaborArrayKey        @"OPGaborArray"
#define kOPLEDArrayKey          @"OPLEDArray"
#define kOPMaxContrastPCKey     @"OPMaxContrastPC"
#define kOPMinContrastPCKey     @"OPMinContrastPC"
#define kOPMaxPreStimMSKey      @"OPMaxPreStimMS"
#define kOPMinPreStimMSKey      @"OPMinPreStimMS"
#define kOPOpticalArrayKey      @"OPOpticalArray"
#define kOPPowerScaleKey        @"OPPowerScale"
#define kOPPowersKey            @"OPPowers"
#define kOPMaxPowerMWKey        @"OPMaxPowerMW"
#define kOPMinPowerMWKey        @"OPMinPowerMW"
#define kOPRampDurMSKey         @"OPRampDurMS"
#define kOPStimDurMSKey         @"OPStimDurMS"
#define kOPVisualStimTypeKey    @"OPVisualStimType"

// Stimulus settings dialog for optical stimulus

#define kOPPulsePowerMWKey      @"OPPulsePowerMW"
#define kOPPulseDurMSKey        @"OPPulseDurMS"
#define kOPDelaysKey            @"OPDelays"
#define kOPMaxDelayMSKey        @"OPMaxDelayMS"
#define kOPMinDelayMSKey        @"OPMinDelayMS"
#define kOPOpticalArrayKey      @"OPOpticalArray"
#define kOPOpticalDelayKey      @"OPOpticalDelay"
#define kOPOpticalRepsKey       @"OPOpticalReps"

// Rig hardware configuration parameters

#define kLLDigitalOutDelayMSKey @"LLProgStartLagMS"
#define kLLPhotodiodeDelayMSKey @"LLPhotodiodeStartLagMS"

#endif  /* NoGlobals */

