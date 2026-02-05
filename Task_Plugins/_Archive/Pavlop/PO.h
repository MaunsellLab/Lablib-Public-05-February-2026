/*
 *  PO.h
 *  Pavlop
 *
 * Support plugin c/Users/Shared/Lablib-Plugins/Pavlopreated for Supriya Ghose to allow control of d' using effort.  It is closely modeled on 
 * SignalDetection2, and uses the same keywords as SignalDetection2. It differs primarily in the way that
 * sample and test orientations are selected.
 *
 *  Copyright 2015-2025 All rights reserved.
 *
 */

#ifndef PO_h
#define PO_h

@import AppKit;

#define kLaserBit           0x0008
#define	kLeverBit			0x0002
#define	kMaxStimuli         12

// The following should be changed to be unique for each application

enum {kLinear = 0, kLogarithmic};
enum {kOptiChannel = 0, kQuenchChannel};
enum {kNoProbe = 0, kVisual, kOnePhoton, kTwoPhoton, kStimTypes};
enum {  kFixOnDigitOutCode = 0x0010,
        kFixateDigitOutCode = 0x0020,
        kStimulusOnDigitOutCode = 0x0030,
        kStimulusOffDigitOutCode = 0x0040,
        kSaccadeDigitOutCode = 0x0050,
        kTrialEndDigitOutCode = 0x0060,
        kTrialStartDigitOutCode = 0x0090};

typedef struct TrialDesc {                          // description of one trial
    BOOL    syntheticData;
    long    preStimMS;
    long    stimulusIndex;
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

typedef struct BlockStatus {
    long	numStim;                                // num contrast changes active
    float   contrastValuesPC[kMaxStimuli];            // list of the contrast values
    float   powerValues[kMaxStimuli];               // list of the power values
    long    numRepsEachStim[kMaxStimuli];           // num reps of each stim, for probe/without probe each
    long	repsRemainingEachStim[kMaxStimuli];  // num reps of each stim remaining;
    long    repsDoneThisBlock;                      // num trials done in this block
    long    repsPerBlock;                           // num of reps in a block
	long	blocksDone;                             // number of blocks completed
    long	blockLimit;                             // number of blocks before stopping
} BlockStatus;

// put parameters set in the Stimulus controller

typedef struct StimSetting {
    long    stimDurMS;
	long	stimOnTimeMS;
	float	eccentricityDeg;
	float	polarAngleDeg;
	float	driftDirectionDeg;
	float	contrastPC;
	long	contrasts;
    long	contrastScale;
	float	maxContrastPC;
	float	minContrastPC;
} StimSetting;

#define kPOSavedDate        @"POSavedDate"

#ifndef	NoGlobals

// Behavior settings dialog

#define kPOBlockLimitKey            @"POBlockLimit"
#define kPOPlaySoundsKey            @"POPlaySounds"
#define kPOErrorTimeoutMSKey        @"POErrorTimeoutMS"
#define kPOIntertrialMS             @"POIntertrialMS"
#define kPOIntertrialMSKey          @"POIntertrialMS"
#define kPOIntertrialJitterPCKey    @"POIntertrialJitterPC"
#define kPOMissTimeoutMSKey         @"POMissTimeoutMS"
#define kPOReactMSKey               @"POReactMS"
#define kPORewardDelayMS            @"PORewardDelayMS"
#define kPOSubjectNumberKey         @"POSubjectNumber"
#define kPOTaskStatusKey            @"POTaskStatus"
#define kPOTooFastMSKey             @"POTooFastMS"

#define kPOMinRunTimeS              @"POMinRunTime"
#define kPOTotalRunTimeS            @"POTotalRunTime"

// Stimulus settings dialog for visual stimulus

#define kPOArrayContrastKey         @"contrast"
#define kPOArrayPowerKey            @"power"
#define kPOArrayRepsKey             @"repetitions"

#define kPOBackGrayKey              @"POBackGray"
#define kPOPreStimMaxMSKey          @"POPreStimMaxMS"
#define kPOPreStimMinMSKey          @"POPreStimMinMS"
#define kPOContrastScaleKey         @"POContrastScale"
#define kPOMaxContrastPCKey         @"POMaxContrastPC"
#define kPOMaxPowerMWKey            @"POMaxPowerMW"
#define kPOMinContrastPCKey         @"POMinContrastPC"
#define kPOMinPowerMWKey            @"POMinPowerMW"
#define kPONumStimKey               @"PONumStim"
#define kPOOptiDurMSKey             @"POOptiDurMS"
#define kPOOptiDelayMSKey           @"POOptiDelayMS"
#define kPOOptiRampMSKey            @"POOptiRampMS"
#define kPOPowersKey                @"POPowers"
#define kPOPowerScaleKey            @"POPowerScale"
#define kPOQuenchDelayMSKey         @"POQuenchDelayMS"
#define kPOQuenchDurMSKey           @"POQuenchDurMS"
#define kPOQuenchPowerMWKey         @"POQuenchPowerMW"
#define kPOStimulusArrayKey         @"POStimulusArray"
#define kPOVisualDurMSKey           @"POVisualDurMS"

#define kPO1PPulsePowerMWKey        @"PO1PPulsePowerMW"

#import "POStimuli.h"
#import "Pavlop.h"

extern BlockStatus              blockStatus;
extern Pavlop                   *task;

#endif

#endif // PO_h

