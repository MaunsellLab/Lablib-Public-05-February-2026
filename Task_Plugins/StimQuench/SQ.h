/*
 *  SQ.h
 *  StimQuench
 *
 * Support plugin c/Users/Shared/Lablib-Plugins/StimQuenchreated for Supriya Ghose to allow control of d' using effort.  It is closely modeled on 
 * SignalDetection2, and uses the same keywords as SignalDetection2. It differs primarily in the way that
 * sample and test orientations are selected.
 *
 *  Copyright 2015-2026 All rights reserved.
 *
 */

#ifndef SQ_h
#define SQ_h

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

#define kSQSavedDate        @"SQSavedDate"

#ifndef	NoGlobals

// Behavior settings dialog

#define kSQBlockLimitKey            @"SQBlockLimit"
#define kSQPlaySoundsKey            @"SQPlaySounds"
#define kSQErrorTimeoutMSKey        @"SQErrorTimeoutMS"
#define kSQIntertrialMS             @"SQIntertrialMS"
#define kSQIntertrialMSKey          @"SQIntertrialMS"
#define kSQIntertrialJitterPCKey    @"SQIntertrialJitterPC"
#define kSQMissTimeoutMSKey         @"SQMissTimeoutMS"
#define kSQReactMSKey               @"SQReactMS"
#define kSQTaskStatusKey            @"SQTaskStatus"
#define kSQTooFastMSKey             @"SQTooFastMS"

#define kSQMinRunTimeS              @"SQMinRunTime"
#define kSQTotalRunTimeS            @"SQTotalRunTime"

// Stimulus settings dialog for visual stimulus

#define kSQArrayContrastKey         @"contrast"
#define kSQArrayPowerKey            @"power"
#define kSQArrayRepsKey             @"repetitions"

#define kSQPreStimMaxMSKey          @"SQPreStimMaxMS"
#define kSQPreStimMinMSKey          @"SQPreStimMinMS"
#define kSQContrastScaleKey         @"SQContrastScale"
#define kSQMaxContrastPCKey         @"SQMaxContrastPC"
#define kSQMaxPowerMWKey            @"SQMaxPowerMW"
#define kSQMinContrastPCKey         @"SQMinContrastPC"
#define kSQMinPowerMWKey            @"SQMinPowerMW"
#define kSQNumStimKey               @"SQNumStim"
#define kSQOptiDurMSKey             @"SQOptiDurMS"
#define kSQOptiDelayMSKey           @"SQOptiDelayMS"
#define kSQOptiRampMSKey            @"SQOptiRampMS"
#define kSQPostResponseMSKey        @"SQPostResponseMS"
#define kSQPowersKey                @"SQPowers"
#define kSQPowerScaleKey            @"SQPowerScale"
#define kSQQuenchDelayMSKey         @"SQQuenchDelayMS"
#define kSQQuenchDurMSKey           @"SQQuenchDurMS"
#define kSQQuenchPowerMWKey         @"SQQuenchPowerMW"
#define kSQStimulusArrayKey         @"SQStimulusArray"
#define kSQVisualDurMSKey           @"SQVisualDurMS"

#define kSQ1PPulsePowerMWKey        @"SQ1PPulsePowerMW"

#import "SQStimuli.h"
#import "StimQuench.h"

extern BlockStatus              blockStatus;
extern BOOL                     resetFlag;
extern StimQuench               *task;

#endif

#endif // SQ_h

