/*
 *  TR.h
 *  Transect
 *
 * Support plugin c/Users/Shared/Lablib-Plugins/Transectreated for Supriya Ghose to allow control of d' using effort.  It is closely modeled on 
 * SignalDetection2, and uses the same keywords as SignalDetection2. It differs primarily in the way that
 * sample and test orientations are selected.
 *
 *  Copyright 2015-2026 All rights reserved.
 *
 */

#ifndef TR_h
#define TR_h

@import AppKit;

#define kLaserBit           0x0008
#define	kLeverBit			0x0002

#define	kMaxStimuli         8

// The following should be changed to be unique for each application

enum {kLinear = 0, kLogarithmic};
enum {kOptiChannel = 0, kQuenchChannel};
enum {kNoProbe = 0, kVisual, kOnePhoton, kTwoPhoton, kStimTypes};
typedef NS_ENUM (short, MapTypes) {kAzimuth = 0, kElevation, kContrast, kPower, kMapTypes};
enum {  kFixOnDigitOutCode = 0x0010,
        kFixateDigitOutCode = 0x0020,
        kStimulusOnDigitOutCode = 0x0030,
        kStimulusOffDigitOutCode = 0x0040,
        kSaccadeDigitOutCode = 0x0050,
        kTrialEndDigitOutCode = 0x0060,
        kTrialStartDigitOutCode = 0x0090};

typedef struct TRBlockStatus {
    long    numAzimuths;
    long    numElevations;
    long    numContrasts;
    long    numPowers;
    float   azimuthsDeg[kMaxStimuli];               // list of the contrast values
    float   elevationsDeg[kMaxStimuli];             // list of the contrast values
    float   contrastsPC[kMaxStimuli];               // list of the contrast values
    float   powersMW[kMaxStimuli];                   // list of the power values
    long    stimDoneThisBlock;                      // num trials done in this block
    long    stimPerBlock;                           // num of reps in a block
    long    blocksDone;                             // number of blocks completed
    long    blockLimit;                             // number of blocks before stopping
} TRBlockStatus;

typedef struct StimDesc {
    BOOL    topUpStimulus;
    long    stimOnFrame;
    long    stimOffFrame;
    long    frameRendered;
    long    frameRateHz;
    float   azimuthDeg;
    float   elevationDeg;
    float   contrastPC;
    float   powerMW;
    long    azimuthIndex;
    long    elevationIndex;
    long    contrastIndex;
    long    powerIndex;
} StimDesc;

typedef struct TrialDesc {                          // description of one trial
    BOOL    syntheticData;
    BOOL    topUpStimulus;
    long    preStimMS;
    float   contrastPC;
    float   optiPowerMW;
    float   quenchPowerMW;
    long    visualDurMS;
    long    optiRampMS;
    long    optiDurMS;
    long    quenchDurMS;
    long    optiDelayMS;
    long    quenchDelayMS;
} TrialDesc;

#define kTRSavedDate        @"TRSavedDate"

#ifndef	NoGlobals

// Behavior settings dialog

#define kTRBlockLimitKey            @"TRBlockLimit"
#define kTRPlaySoundsKey            @"TRPlaySounds"
#define kTRErrorTimeoutMSKey        @"TRErrorTimeoutMS"
#define kTRIntertrialMS             @"TRIntertrialMS"
#define kTRIntertrialMSKey          @"TRIntertrialMS"
#define kTRIntertrialJitterPCKey    @"TRIntertrialJitterPC"
#define kTRMissTimeoutMSKey         @"TRMissTimeoutMS"
#define kTRReactMSKey               @"TRReactMS"
#define kTRTaskStatusKey            @"TRTaskStatus"
#define kTRTooFastMSKey             @"TRTooFastMS"

#define kTRMinRunTimeS              @"TRMinRunTime"
#define kTRTotalRunTimeS            @"TRTotalRunTime"

// Stimulus settings dialog for visual stimulus

#define kTRArrayContrastKey         @"contrast"
#define kTRArrayPowerKey            @"power"
#define kTRArrayRepsKey             @"repetitions"

#define kTRPreStimMaxMSKey          @"TRPreStimMaxMS"
#define kTRPreStimMinMSKey          @"TRPreStimMinMS"
#define kTROptiDurMSKey             @"TROptiDurMS"
#define kTROptiDelayMSKey           @"TROptiDelayMS"
#define kTROptiRampMSKey            @"TROptiRampMS"
#define kTRQuenchDelayMSKey         @"TRQuenchDelayMS"
#define kTRQuenchDurMSKey           @"TRQuenchDurMS"
#define kTRQuenchPowerMWKey         @"TRQuenchPowerMW"
#define kTRStimCountsArrayKey       @"TRStimCountsArray"
#define kTRStimValuesArrayKey       @"TRStimValuesArray"
#define kTRTopUpFractionKey         @"TRTopUpFraction"
#define kTRTopUpContrastPCKey       @"TRTopUpContrastPC"
#define kTRVisualDurMSKey           @"TRVisualDurMS"

#import "Transect.h"

extern TRBlockStatus    trBlockStatus;
extern Transect         *task;

#endif

#endif // TR_h

