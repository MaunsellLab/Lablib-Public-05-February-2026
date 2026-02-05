/*
 *  OM.h
 *  OptoMap
 *
 * Support plugin c/Users/Shared/Lablib-Plugins/OptoMapreated for Supriya Ghose to allow control of d' using effort.  It is closely modeled on 
 * SignalDetection2, and uses the same keywords as SignalDetection2. It differs primarily in the way that
 * sample and test orientations are selected.
 *
 *  Copyright 2015-2025 All rights reserved.
 *
 */

#ifndef OM_h
#define OM_h

#import <Lablib/LLScheduleController.h>

#define kLaserBit           0x0008
#define	kLeverBit			0x0002

#define kNumParams          3
#define	kMaxStimuli         12

// The following should be changed to be unique for each application

enum {kLinear = 0, kLogarithmic};
enum {kOptoChannel = 0, kQuenchChannel};
enum {kNoProbe = 0, kVisual, kOnePhoton, kTwoPhoton, kStimTypes};
typedef NS_ENUM (long, ParamType) {kOMContrast = 0, kOMDirection, kOMPower};
enum {  kFixOnDigitOutCode = 0x0010,
        kFixateDigitOutCode = 0x0020,
        kStimulusOnDigitOutCode = 0x0030,
        kStimulusOffDigitOutCode = 0x0040,
        kSaccadeDigitOutCode = 0x0050,
        kTrialEndDigitOutCode = 0x0060,
        kTrialStartDigitOutCode = 0x0090};

typedef struct BlockStatus {
    long    numStim[kNumParams];                    // num of stim values active for each parameter
    float   contrastValuesPC[kMaxStimuli];          // list of the contrast values
    float   directionValuesDeg[kMaxStimuli];        // list of the power values
    float   powerValuesMW[kMaxStimuli];             // list of the power values
    long    stimDoneThisBlock;                      // num trials done in this block
    long    stimPerBlock;                           // num of reps in a block
    long    blocksDone;                             // number of blocks completed
    long    blockLimit;                             // number of blocks before stopping
} BlockStatus;

typedef struct TrialDesc {                          // description of one trial
    BOOL    syntheticData;
    long    preStimMS;
    long    contrastIndex;
    long    directionIndex;
    long    powerIndex;
    float   contrastPC;
    float   directionDeg;
    float   optoPowerMW;
    float   quenchPowerMW;
    long    visualDurMS;
    long    optoRampMS;
    long    optoDurMS;
    long    quenchDurMS;
    long    optoDelayMS;
    long    quenchDelayMS;
} TrialDesc;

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

#define kOMSavedDate        @"OMSavedDate"

#ifndef	NoGlobals

// Behavior settings dialog

#define kOMBlockLimitKey            @"OMBlockLimit"
#define kOMPlaySoundsKey            @"OMPlaySounds"
#define kOMErrorTimeoutMSKey        @"OMErrorTimeoutMS"
#define kOMIntertrialMS             @"OMIntertrialMS"
#define kOMIntertrialMSKey          @"OMIntertrialMS"
#define kOMIntertrialJitterPCKey    @"OMIntertrialJitterPC"
#define kOMMissTimeoutMSKey         @"OMMissTimeoutMS"
#define kOMReactMSKey               @"OMReactMS"
#define kOMSubjectNumberKey         @"OMSubjectNumber"
#define kOMTaskStatusKey            @"OMTaskStatus"
#define kOMTooFastMSKey             @"OMTooFastMS"

#define kOMMinRunTimeS              @"OMMinRunTime"
#define kOMTotalRunTimeS            @"OMTotalRunTime"

// Stimulus settings dialog for visual stimulus

#define kOMArrayContrastKey         @"contrast"
#define kOMArrayPowerKey            @"power"
#define kOMArrayRepsKey             @"repetitions"

#define kOMPreStimMaxMSKey          @"OMPreStimMaxMS"
#define kOMPreStimMinMSKey          @"OMPreStimMinMS"
#define kOMContrastScaleKey         @"OMContrastScale"
#define kOMOptoDurMSKey             @"OMOptoDurMS"
#define kOMOptoDelayMSKey           @"OMOptoDelayMS"
#define kOMOptoRampMSKey            @"OMOptoRampMS"
#define kOMPowerScaleKey            @"OMPowerScale"
#define kOMQuenchDelayMSKey         @"OMQuenchDelayMS"
#define kOMQuenchDurMSKey           @"OMQuenchDurMS"
#define kOMQuenchPowerMWKey         @"OMQuenchPowerMW"
#define kOMStimTableKey             @"OMStimTable"
#define kOMVisualDurMSKey           @"OMVisualDurMS"

#define kOM1PPulsePowerMWKey        @"OM1PPulsePowerMW"

#import "OMStimuli.h"
#import "OptoMap.h"

extern BlockStatus              blockStatus;
extern BOOL                     resetFlag;
extern OptoMap               *task;

#endif

#endif // OM_h

