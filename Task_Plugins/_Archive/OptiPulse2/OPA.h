/*
 *  OPA.h
 *  OptiPulse2
 *
 *  Copyright (c) 2018-2020 All rights reserved.
 *
 */

#import <AppKit/AppKit.h>
#import <Lablib/Lablib.h>

#define kLaserBit       0x0008
#define kLeverBit       0x0002
#define kMaxStim        12
#define kMaxDelays      3                       // NB: Index 0 is reserved for no optical stimulus: 2 real delays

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
    long    gaborStartFrame;                        // start of gabor/ramp
    long    gaborRampEndFrame;                      // end of ramp
    long    gaborEndFrame;                          // end of gabor
    long    stimEndFrame;                           // end of gabor and opto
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
    long    numRepsEachValue[kMaxStim][kMaxDelays]; // num reps of each change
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

#define kOPASavedDate           @"OPASavedDate"

#ifndef    NoGlobals

#define kKNAO0CalibrationKey    @"KNAO0Calibration"
#define kKNAO1CalibrationKey    @"KNAO1Calibration"
#define kOPATaskStatusKey       @"OPATaskStatus"

// Behavior settings dialog

#define kOPAAcquireMSKey                @"OPAAcquireMS"
#define kOPABlockLimitKey               @"OPABlockLimit"
#define kOPAConseqRewardLimit           @"OPAConseqRewardLimit"
#define kOPADoSoundsKey                 @"OPADoSounds"
#define kOPAErrorTimeoutMS              @"OPAErrorTimeoutMS"
#define kOPAIntertrialMS                @"OPAIntertrialMS"
#define kOPAIntertrialMSKey             @"OPAIntertrialMS"
#define kOPAIntertrialJitterPCKey       @"OPAIntertrialJitterPC"
#define kOPARewardedTimeMSKey           @"OPARewardedTimeMS"
#define kOPARewardULKey                 @"OPARewardUL"
#define kOPARespLimitMSKey              @"OPARespLimitMS"
#define kOPASubjectNumberKey            @"OPASubjectNumber"
#define kOPATooFastMSKey                @"OPATooFastMS"
#define kOPAWaitIfBlockedKey            @"OPAWaitIfBlocked"
#define kOPAMinRunTimeS                 @"OPAMinRunTime"
#define kOPATotalRunTimeS               @"OPATotalRunTime"

// Stimulus settings dialog for visual stimulus

#define kOPAContrastsKey            @"OPAContrasts"
#define kOPAContrastScaleKey        @"OPAContrastScale"
#define kOPAIdleGrayKey             @"OPAIdleGray"
#define kOPAGaborArrayKey           @"OPAGaborArray"
#define kOPALEDArrayKey             @"OPALEDArray"
#define kOPAMaxContrastPCKey        @"OPAMaxContrastPC"
#define kOPAMinContrastPCKey        @"OPAMinContrastPC"
#define kOPAMaxPreStimMSKey         @"OPAMaxPreStimMS"
#define kOPAMinPreStimMSKey         @"OPAMinPreStimMS"
//#define kOPAPhotodiodeTriggerKey    @"OPAPhotodiodeTrigger"
#define kOPAPowerScaleKey           @"OPAPowerScale"
#define kOPAPowersKey               @"OPAPowers"
#define kOPAMaxPowerMWKey           @"OPAMaxPowerMW"
#define kOPAMinPowerMWKey           @"OPAMinPowerMW"
#define kOPARampDurMSKey            @"OPARampDurMS"
#define kOPAStimDurMSKey            @"OPAStimDurMS"
#define kOPAVisualStimTypeKey       @"OPAVisualStimType"

// Stimulus settings dialog for optical stimulus

#define kOPADelay0MSKey         @"OPADelay0MS"
#define kOPADelay1MSKey         @"OPADelay1MS"
#define kOPAPulsePowerMWKey     @"OPAPulsePowerMW"
#define kOPAPulseDurMSKey       @"OPAPulseDurMS"
#define kOPANumDelaysKey        @"OPANumDelays"
#define kOPAOpticalDelayKey     @"OPAOpticalDelay"
#define kOPAOpticalRepsKey      @"OPAOpticalReps"

// Rig hardware configuration parameters

#import "OptiPulse2.h"

extern OptiPulse2   *task;
extern BlockStatus  blockStatus;

#endif  /* NoGlobals */

