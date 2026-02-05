/*
 *  ID.h
 *  IncDec
 *
 * Support plugin c/Users/Shared/Lablib-Plugins/IncDecreated for Supriya Ghose to allow control of d' using effort.  It is closely modeled on 
 * SignalDetection2, and uses the same keywords as SignalDetection2. It differs primarily in the way that
 * sample and test orientations are selected.
 *
 *  Copyright (c) 2017-2021 All rights reserved.
 *
 */

#import <AppKit/AppKit.h>
#import <Lablib/Lablib.h>

#define kPI          		(atan(1) * 4)
#define k2PI         		(atan(1) * 4 * 2)
#define kRadiansPerDeg      (kPI / 180.0)
#define kDegPerRadian		(180.0 / kPI)
#define kLaserBit           0x0008
#define	kLeverBit			0x0002
//#define    kRewardBit            0x0001

// Maximum number of increments and decrements (together -- 2 * steps in the dialog)
#define	kMaxStep            12

// The following should be changed to be unique for each application

typedef NS_ENUM(long, StimType) {kProbe = 0, kDetect, kStimTypes};

enum {kLinear = 0, kLogarithmic};
//enum {kLeftArrowKey = 123, kRightArrowKey, kDownArrowKey, kUpArrowKey};
enum {  kFixOnDigitOutCode = 0x0010,
        kFixateDigitOutCode = 0x0020,
        kStimulusOnDigitOutCode = 0x0030,
        kStimulusOffDigitOutCode = 0x0040,
        kSaccadeDigitOutCode = 0x0050,
        kTrialEndDigitOutCode = 0x0060,
        kTrialStartDigitOutCode = 0x0090};

typedef struct TrialDesc {                          // description of one trial
    long    stimIndex;
    float   visualBasePC;
    float   visualStimPC;
    long    visualDurMS;
    float   powerBaseMW;
    float   powerStimMW;
    long    powerDurMS;
    long    gaborStartFrame;
    long    gaborEndFrame;
    long    stimEndFrame;
    long    delayMS;                                // delay NIDAC relative to visual stimulius
    long    delayOptoFromTriggerMS;                 // delay after NIDAQ trigger
    long    preStimMS;
    BOOL    syntheticData;
} TrialDesc;

typedef struct BlockStatus {
    long    numDelays;                              // num delay values active
    long    numStim;                                // number of  stimulus levels active
    float   stimContrastsPC[kMaxStep];              // list of the contrast values
    float   stimPowersMW[kMaxStep];                 // list of the power values
    long    numRepsEachValue[kMaxStep];             // num reps of each change
    long	repsRemainingEachValue[kMaxStep];       // num changes remaining;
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
	float	powerMW;
	long	powers;
    long	powerScale;
	float	maxPowerMW;
	float	minPowerMW;
} StimSetting;

#define kIDSavedDate        @"IDSavedDate"

#ifndef	NoGlobals

#define kKNAO0CalibrationKey        @"KNAO0Calibration"
#define kKNAO1CalibrationKey        @"KNAO1Calibration"
#define kIDTaskStatusKey            @"IDTaskStatus"

// Behavior settings dialog

#define kIDAcquireMSKey             @"IDAcquireMS"
#define kIDLeverFixationMSKey       @"IDLeverFixationMS"
#define kIDBlockLimitKey            @"IDBlockLimit"
#define kIDErrorTimeoutMS           @"IDErrorTimeoutMS"
#define kIDDoSoundsKey              @"IDDoSounds"
#define kIDDoFreeRunKey             @"IDDoFreeRun"
#define kIDIntertrialMS             @"IDIntertrialMS"
#define kIDIntertrialMSKey          @"IDIntertrialMS"
#define kIDIntertrialJitterPCKey    @"IDIntertrialJitterPC"
#define kIDRespLimitMSKey           @"IDRespLimitMS"
#define kIDSubjectNumberKey         @"IDSubjectNumber"
#define kIDTooFastMSKey             @"IDTooFastMS"
#define kIDWaitIfBlockedKey         @"IDWaitIfBlocked"
#define kIDMinRunTimeS              @"IDMinRunTime"
#define kIDTotalRunTimeS            @"IDTotalRunTime"
#define kIDWaitMatlabKey            @"IDWaitMatlab"

// Stimulus settings dialog for visual stimulus

#define kIDBaseContrastKey      @"IDGaborContrast"
#define kIDBasePowerMWKey       @"IDBasePowerMW"
#define kIDStepsKey             @"IDSteps"
#define kIDContrastScaleKey     @"IDContrastScale"
#define kIDMaxContrastPCKey     @"IDMaxContrastPC"
#define kIDMinContrastPCKey     @"IDMinContrastPC"
#define kIDMaxPowerMWKey        @"IDMaxPowerMW"
#define kIDMinPowerMWKey        @"IDMinPowerMW"
#define kIDMaxPreStimMSKey      @"IDMaxPreStimMS"
#define kIDMinPreStimMSKey      @"IDMinPreStimMS"
#define kIDPowerScaleKey        @"IDPowerScale"
#define kIDStimArrayKey         @"IDStimArray"
#define kIDStimDurMSKey         @"IDStimDurMS"
#define kIDStimTypeKey          @"IDStimType"

// Stimulus settings dialog for optical stimulus

#define kIDPulseDurMSKey    @"IDPulseDurMS"
#define kIDOpticalDelayKey  @"IDOpticalDelay"
#define kIDOpticalRepsKey   @"IDOpticalReps"

extern long		argRand;

#import "IDStimuli.h"
#import "IncDec.h"

@class IncDec;

extern BlockStatus              blockStatus;
extern id                       nidaqTask;
extern BOOL                     resetFlag;
extern LLScheduleController     *scheduler;
extern double                   stimulusOnTimeS;
extern IncDec                   *task;
extern long                     trialCounter;
extern float                    trialRewardUL;

#endif  /* NoGlobals */


