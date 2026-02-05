/*
 *  OKP.h
 *  OKPower
 *
 *  Copyright 2018-2024 All rights reserved.
 *
 */

@import AppKit;

#define kMaxVisStim     12
typedef NS_ENUM (long, OptoType) {kOptoZeroMW = 0, kOptoLoMW, kOptoHiMW, kNumOptoMW};

enum {kLinear = 0, kLogarithmic};

typedef struct TrialDesc {                          // description of one trial
    long    serialNumber;
    long    visualStimIndex;
    float   visualStimValue;
    long    visualDurMS;
    long    visualRampDurMS;
    long    gaborStartFrame;                        // start of gabor/ramp
    long    gaborRampEndFrame;                      // end of ramp
    long    gaborEndFrame;                          // end of gabor
    long    optoIndex;                              // index of delay value
    float   pulseContrast;                          // contrast of modulation [0:1]
    long    pulseDurMS;                             // duration of individual optogenetic pulses
    long    delayLEDFromTriggerMS;                  // delay after photodiode trigger
    float   meanPowerMW;                            // mean optogenetic power
    long    preStimMS;                              // time before stimulus onset
    BOOL    syntheticData;                          // synthetic digital input (fake mouse)
    BOOL    syntheticDigitalOutput;                 // synthetic digital output (no lab hardware)
} TrialDesc;

typedef struct BlockStatus {
    long    numVisualStim;                                  // number of visual stimulus levels active
    float   stimValues[kMaxVisStim];                        // list of the contrast values
    long    numRepsEachValue[kMaxVisStim][kNumOptoMW];      // num reps of each change
    long    repsRemainingEachValue[kMaxVisStim][kNumOptoMW]; // num changes remaining;
    long    repsDoneThisBlock;                              // num trials done in this block
    long    repsPerBlock;                                   // num of reps in a block
    long    blocksDone;                                     // number of blocks completed
    long    blockLimit;                                     // number of blocks before stopping
} BlockStatus;

// parameters set in the Stimulus dialog

typedef struct StimSetting {
    long    stimDurMS;
    long    stimOnTimeMS;
    float   eccentricityDeg;
    float   polarAngleDeg;
    float   driftDirectionDeg;
    float   meanPowerMW;
    long    powers;
    long    powerScale;
    float   maxPowerMW;
    float   minPowerMW;
} StimSetting;

#define kOKPSavedDate           @"OKPSavedDate"

#ifndef    NoGlobals

#define kOKPTaskStatusKey       @"OKPTaskStatus"

// Behavior settings dialog
#define kOKPErrorTimeoutMSKey        @"OKPErrorTimeoutMS"
#define kOKPBlockLimitKey            @"OKPBlockLimit"
#define kOKPConseqRewardLimit        @"OKPConseqRewardLimit"
#define kOKPMissTimeoutMSKey         @"OKPMissTimeoutMS"
#define kOKPRewardULKey              @"OKPRewardUL"
#define kOKPRespLimitMSKey           @"OKPRespLimitMS"
#define kOKPSubjectNumberKey         @"OKPSubjectNumber"
#define kOKPTooFastMSKey             @"OKPTooFastMS"
#define kOKPMinRunTimeS              @"OKPMinRunTime"
#define kOKPTotalRunTimeS            @"OKPTotalRunTime"

// Stimulus settings dialog for visual stimulus
#define kOKPContrastsKey            @"OKPContrasts"
#define kOKPContrastScaleKey        @"OKPContrastScale"
#define kOKPIdleGrayKey             @"OKPIdleGray"
#define kOKPGaborArrayKey           @"OKPGaborArray"
#define kOKPMaxContrastPCKey        @"OKPMaxContrastPC"
#define kOKPMinContrastPCKey        @"OKPMinContrastPC"
#define kOKPMaxPreStimMSKey         @"OKPMaxPreStimMS"
#define kOKPMinPreStimMSKey         @"OKPMinPreStimMS"
#define kOKPRampDurMSKey            @"OKPRampDurMS"
#define kOKPStimDurMSKey            @"OKPStimDurMS"

// Stimulus settings dialog for optical stimulus
#define kOKPHiMeanPowerMWKey     @"OKPHiMeanPowerMW"
#define kOKPLoMeanPowerMWKey     @"OKPLoMeanPowerMW"
#define kOKPPulseContrastKey     @"OKPPulseContrast"
#define kOKPPulseDurMSKey        @"OKPPulseDurMS"
#define kOKPOpticalDelayKey      @"OKPOpticalDelay"
#define kOKPOpticalRepsKey       @"OKPOpticalReps"

// Rig hardware configuration parameters
#import "OKPower.h"

extern OKPower   *task;
extern BlockStatus  blockStatus;

#endif  /* NoGlobals */

