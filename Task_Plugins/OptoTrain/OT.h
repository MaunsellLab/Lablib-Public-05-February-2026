/*
 *  OT.h
 *  OptoTrain
 *
 * Support plugin c/Users/Shared/Lablib-Plugins/OptoTrainreated for Supriya Ghose to allow control of d' using effort.  It is closely modeled on 
 * SignalDetection2, and uses the same keywords as SignalDetection2. It differs primarily in the way that
 * sample and test orientations are selected.
 *
 *  Copyright 2015-2026 All rights reserved.
 *
 */

#ifndef OT_h
#define OT_h

@import AppKit;
#import <Lablib/LLOptoTrain.h>

#define kLaserBit           0x0008
#define	kLeverBit			0x0002
#define	kMaxStimuli         12

typedef NS_ENUM(long, OptoTypes) {kNoOptoStim = 0, kOptoStim, kNumOptoTypes};
typedef NS_ENUM(long, OptoTrigger) {kGaborTrigger = 0, kLeverTrigger, kNumOptoTriggers};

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
    long    optoIndex;
    float   contrastPC;
    float   optoPowerMW;
    long    visualDurMS;
    long    optoRampMS;
    long    optoDurMS;
    long    optoDelayMS;
} TrialDesc;

typedef struct BlockStatus {
    long	numStim;                                            // num contrast changes active
    OptoTrigger optoTrigger;                                    // type of opto trigger (stim/lever)
    float   contrastValuesPC[kMaxStimuli];                      // list of the contrast values
    float   powerValues[kMaxStimuli];                           // list of the power values
    long    numRepsEachStim[kNumOptoTypes][kMaxStimuli];        // num reps of each stim, for probe/without probe each
    long	repsRemainingEachStim[kNumOptoTypes][kMaxStimuli];  // num reps of each stim remaining;
    long    repsDoneThisBlock;                                  // num trials done in this block
    long    repsPerBlock;                                       // num of reps in a block
	long	blocksDone;                                         // number of blocks completed
    long	blockLimit;                                         // number of blocks before stopping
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

#define kOTSavedDate        @"OTSavedDate"

#ifndef	NoGlobals

// Behavior settings dialog

#define kOTBlockLimitKey            @"OTBlockLimit"
#define kOTPlaySoundsKey            @"OTPlaySounds"
#define kOTErrorTimeoutMSKey        @"OTErrorTimeoutMS"
#define kOTIntertrialMS             @"OTIntertrialMS"
#define kOTIntertrialMSKey          @"OTIntertrialMS"
#define kOTIntertrialJitterPCKey    @"OTIntertrialJitterPC"
#define kOTMinRunTimeS              @"OTMinRunTime"
#define kOTMissTimeoutMSKey         @"OTMissTimeoutMS"
#define kOTPostResponseMSKey        @"OTPostResponseMS"
#define kOTReactMSKey               @"OTReactMS"
#define kOTTaskStatusKey            @"OTTaskStatus"
#define kOTTooFastMSKey             @"OTTooFastMS"
#define kOTTotalRunTimeS            @"OTTotalRunTime"

// Stimulus settings dialog for visual stimulus

#define kOTArrayContrastKey         @"contrast"
#define kOTArrayPowerKey            @"power"
#define kOTArrayNoOptoRepsKey       @"repsNoOpto"
#define kOTArrayOptoRepsKey         @"repsOpto"
#define kOTContrastScaleKey         @"OTContrastScale"
#define kOTDefaultPowerMWKey        @"OTDefaultPowerMW"
#define kOTMaxContrastPCKey         @"OTMaxContrastPC"
#define kOTMinContrastPCKey         @"OTMinContrastPC"
#define kOTNumStimKey               @"OTNumStim"
#define kOTOptoTriggerKey           @"OTOptoTrigger"
#define kOTPreStimMaxMSKey          @"OTPreStimMaxMS"
#define kOTPreStimMinMSKey          @"OTPreStimMinMS"
#define kOTStimulusArrayKey         @"OTStimulusArray"
#define kOTVisualDurMSKey           @"OTVisualDurMS"

#import "OTStimuli.h"
#import "OptoTrain.h"

extern OptoTrain                *OTTask;

#endif

#endif // OT_h

