/*
 *  TP.h
 *  TPOP
 *
 * Support plugin c/Users/Shared/Lablib-Plugins/TPOPreated for Supriya Ghose to allow control of d' using effort.  It is closely modeled on 
 * SignalDetection2, and uses the same keywords as SignalDetection2. It differs primarily in the way that
 * sample and test orientations are selected.
 *
 *  Copyright (c) 2015-2020 All rights reserved.
 *
 */

#ifndef TP_h
#define TP_h

#import <AppKit/AppKit.h>
#import <Lablib/Lablib.h>

#define kPI          		(atan(1) * 4)
#define k2PI         		(atan(1) * 4 * 2)
#define kRadiansPerDeg      (kPI / 180.0)
#define kDegPerRadian		(180.0 / kPI)

#define kLaserBit           0x0008
#define	kLeverBit			0x0002
//#define    kRewardBit            0x0001

#define	kMaxStimuli         12

// The following should be changed to be unique for each application

enum {kLinear = 0, kLogarithmic};
enum {kNoProbe = 0, kVisual, kOnePhoton, kTwoPhoton, kStimTypes};
enum {kLeftArrowKey = 123, kRightArrowKey, kDownArrowKey, kUpArrowKey};
enum {  kFixOnDigitOutCode = 0x0010,
        kFixateDigitOutCode = 0x0020,
        kStimulusOnDigitOutCode = 0x0030,
        kStimulusOffDigitOutCode = 0x0040,
        kSaccadeDigitOutCode = 0x0050,
        kTrialEndDigitOutCode = 0x0060,
        kTrialStartDigitOutCode = 0x0090};

typedef struct TrialDesc {                          // description of one trial
    long    primaryStimType;
    long    primaryStimIndex;
    float   primaryStimValue;
    BOOL    probeTrial;
    long    probeStimType;
    float   probeStimValue;
    long    preStimMS;
} TrialDesc;

typedef struct BlockStatus {
    long    primaryStimType;                        // primary type
    long    probeStimType;                          // probe type
    long	numStim;                                // num contrast changes active
    float	stimValues[kMaxStimuli];                // list of the contrast values
    long    numRepsEachStim[kMaxStimuli];           // num reps of each stim, for probe/without probe each
    long	repsRemainingEachStim[2][kMaxStimuli];  // num reps of each stim remaining, with/without probe;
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

#define kTPSavedDate        @"TPSavedDate"

#ifndef	NoGlobals

// Behavior settings dialog

#define kTPAcquireMSKey             @"TPAcquireMS"
#define kTPBlockLimitKey            @"TPBlockLimit"
#define kTPConseqRewardLimit        @"TPConseqRewardLimit"
#define kTPDoSoundsKey              @"TPDoSounds"
#define kTPIntertrialMS             @"TPIntertrialMS"
#define kTPIntertrialMSKey          @"TPIntertrialMS"
#define kTPIntertrialJitterPCKey    @"TPIntertrialJitterPC"
#define kTPPulsePowerMWKey          @"TPPulsePowerMW"
#define kTPRewardULKey              @"TPRewardUL"
#define kTPRespLimitMSKey           @"TPRespLimitMS"
#define kTPSubjectNumberKey         @"TPSubjectNumber"
#define kTPTaskStatusKey            @"TPTaskStatus"
#define kTPTooFastMSKey             @"TPTooFastMS"
#define kTPWaitIfBlockedKey         @"TPWaitIfBlocked"

#define kTPMinRunTimeS              @"TPMinRunTime"
#define kTPTotalRunTimeS            @"TPTotalRunTime"

// Stimulus settings dialog for visual stimulus

#define kTPMaxPreStimMSKey          @"TPMaxPreStimMS"
#define kTPMinPreStimMSKey          @"TPMinPreStimMS"
#define kTPStimDurMSKey             @"TPStimDurMS"
#define kTPContrastScaleKey         @"TPContrastScale"
#define kTPContrastsKey             @"TPContrasts"
#define kTPMaxContrastPCKey         @"TPMaxContrastPC"
#define kTPMaxPowerMWKey            @"TPMaxPowerMW"
#define kTPMinContrastPCKey         @"TPMinContrastPC"
#define kTPMinPowerMWKey            @"TPMinPowerMW"
#define kTPPowersKey                @"TPPowers"
#define kTPPowerScaleKey            @"TPPowerScale"
#define kTPPrimaryStimulusKey       @"TPPrimaryStimulus"
#define kTPProbeStimulusKey         @"TPProbeStimulus"
#define kTPVisualArrayKey           @"TPVisualArray"
#define kTP1PArrayKey               @"TP1PArray"
#define kTPArrayValueKey            @"value"
#define kTPArrayRepsKey             @"repetitions"

#define kTP1PPulsePowerMWKey        @"TP1PPulsePowerMW"
#define kTP1PPulseDurMSKey          @"TP1PPulseDurMS"
#define kTP1PPulseDelayMSKey        @"TP1PPulseDelayMS"
#define kTP2PPulsePowerMWKey        @"TP2PPulsePowerMW"

#import "TPStimuli.h"

extern BlockStatus              blockStatus;
extern short                    keyCode;
extern id                       nidaqTask;
extern BOOL                     resetFlag;
extern LLScheduleController     *scheduler;
extern TPStimuli                *stimuli;
extern double                   stimulusOnTimeS;
extern long                     trialCounter;
extern float                    trialRewardUL;

#endif

extern LLTaskPlugIn            *task;

#endif // TP_h
