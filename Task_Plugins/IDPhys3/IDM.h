/*
 *  IDM.h
 *  IDPhys3
 *
 *  Copyright 2006-2026 All rights reserved.
 *
 */

@import AppKit;
#import <Lablib/LLStandardDataEvents.h>

#define kMaxCohStep     6           // max number of coherence steps

// The following should be changed to be unique for each application

typedef NS_ENUM (long, DirType) {kPrefDir = 0, kNullDir, kNumDirTypes};
typedef NS_ENUM (long, ChangeType) {kDecChange = 0, kIncChange, kNumChangeTypes};
typedef NS_ENUM (long, DotsSide) {kRFDots = 0, kOppDots, kNumSides};
typedef NS_ENUM (long, TestStim) {kBothStim = 0, kNoNull, kIncPrefDecNull, kIncNullDecPref};
typedef NS_ENUM (long, ExtendedEOTType) {kMyEOTCorrect = 0, kMyEOTWrong, kMyEOTEarlyCorrect, kMyEOTEarlyWrong,
    kMyEOTBroke, kMyEOTIgnored, kMyEOTQuit, kMyEOTFailed, kMyEOTTypes};

typedef struct BehaviorSetting {
    long    intertrialMS;
    long    acquireMS;
    long    fixGraceMS;
    long    fixateMS;
    long    responseTimeMS;
    long    tooFastMS;
    long    minSaccadeDurMS;
    long    breakPunishMS;
    long    rewardMS;
    float   fixWinWidthDeg;
    float   respWinWidthDeg;
} BehaviorSetting;

typedef struct BlockStatus {
    long    baseValue;                                              // base coherence for current block
    long    baseValues[kNumChangeTypes];                            // base coherences for decs and inc
    long    numInstructTrials;                                      // number of instruction trials
    long    numSteps[kNumChangeTypes];                              // number of steps from each change type
    long    stepValue[kNumChangeTypes][kMaxCohStep];                // step endpoints for each change type
    long    numRepsEachBlock[kNumDirTypes][kNumChangeTypes][kMaxCohStep]; // num reps each step/coh/dir
    long    repsRemainingInBlock[kNumDirTypes][kNumChangeTypes][kMaxCohStep]; // num reps remaining each step/coh/dir
    long    repsPerBlock[kNumDirTypes][kNumChangeTypes];            // number of reps in each block
    long    repsDoneThisBlock[kNumDirTypes][kNumChangeTypes];       // num reps done of each type
    long    driftDirType;                                           // currently selected drift direction type
    long    changeType;                                             // currently selected change type
    long    instructDone;                                           // number of instruction trials done
    long    changesDone;                                            // number of change types completed in block
    long    driftDirsDone;                                          // number of drift directions done in block
    long    blocksDone;
    long    blockLimit;
} BlockStatus;

typedef struct TrialDesc {
    BOOL        instructTrial;      // instruction trial
    DotsSide    changeSide;         // side on which the change occurs
    long        preStepMS;          // duration of the base coherence
    long        stepMS;             // duration of the step coherence
    long        targetDelayMS;      // delay from step end to target onset
    long        driftDirIndex;      // index of dot drift direction
    long        changeIndex;        // index of sign of coherence change
    long        stepIndex;          // index of coherence step to be used
    long        baseValue;          // base coherence
    long        stepValue;          // step coherence
    BOOL        frozenDots;         // whether the dot noise is frozen
    float       driftDirDeg;        // dot drift direction
} TrialDesc;

#ifndef	NoGlobals

// Behavior settings dialog
#define kIDMAcquireMSKey            @"IDMAcquireMS"
#define kIDMBiasPersistKey          @"IDMBiasPersist"
#define kIDMBlockLimitKey           @"IDMBlockLimit"
#define kIDMCorrectBiasKey          @"IDMCorrectBias"
#define kIDMErrorTimeoutMSKey       @"IDMErrorTimeoutMS"
#define kIDMFixateMSKey             @"IDMFixateMS"
#define kIDMFixateJitterPCKey       @"IDMFixateJitterPC"
#define kIDMFixWindowWidthDegKey    @"IDMFixWindowWidthDeg"
#define kIDMIncTargetAziDegKey      @"IDM1FixAzimuthDeg"
#define kIDMIncTargetEleDegKey      @"IDM1FixElevationDeg"
#define kIDMIntertrialMSKey         @"IDMIntertrialMS"
#define kIDMMissTimeoutMSKey        @"IDMMissTimeoutMS"
#define kIDMReactMSKey              @"IDMReactMS"
#define kIDMResetCohStepsKey        @"IDMResetCohSteps"
#define kIDMRespWindowWidthDegKey   @"IDMRespWindowWidthDeg"
#define kIDMRewardAdjustPCKey       @"IDMRewardAdjustPC"
#define kIDMSaccadeTimeMSKey        @"IDMSaccadeTimeMS"
#define kIDMTargetDelayMSKey        @"IDMTargetDelayMS"
#define kIDMTargetJitterPCKey       @"IDMTargetJitterPC"
#define kIDMTargetViewMSKey         @"IDMTargetViewMS"
#define kIDMTaskStatusKey           @"IDMTaskStatus"
#define kIDMWrongPunishMSKey        @"IDMWrongPunishMS"

// Stimulus Parameters
#define kIDMCohDecStepArrayKey      @"IDMCohDecStepArray"
#define kIDMCohIncStepArrayKey      @"IDMCohIncStepArray"
#define kIDMDecBaseCohPCKey         @"IDMDecBaseCohPC"
#define kIDMDecSpeedCueKey          @"IDMDecSpeedCue"
#define kIDMDotsAziDegKey           @"IDMRFDotsAzimuthDeg"
#define kIDMDotsDensityKey          @"IDMRFDotsDensity"
#define kIDMDotsDiameterDegKey      @"IDMRFDotsDotDiameterDeg"
#define kIDMDotsEleDegKey           @"IDMRFDotsElevationDeg"
#define kIDMDotsRadiusDegKey        @"IDMRFDotsRadiusDeg"
#define kIDMFrozenDotsKey           @"IDMFrozenDots"
#define kIDMIncBaseCohPCKey         @"IDMIncBaseCohPC"
#define kIDMIncSpeedCueKey          @"IDMIncSpeedCue"
#define kIDMInstructTrialsKey       @"IDMInstructTrials"
#define kIDMPreStepMSKey            @"IDMPreStepMS"
#define kIDMNumCohDecStepsKey       @"IDMNumCohDecSteps"
#define kIDMNumCohIncStepsKey       @"IDMNumCohIncSteps"
#define kIDMPrefDirDegKey           @"IDMPrefDirDeg"
#define kIDMScaleDotsKey            @"IDMScaleDots"
#define kIDMStepMSKey               @"IDMStepMS"
#define kIDMTestStimKey             @"IDMTestStim"
#define kIDMWrongDotsAlphaKey       @"IDMWrongDotsAlpha"
#define kIDMWrongTargetAlphaKey     @"IDMWrongTargetAlpha"

#import "IDPhys3.h"
extern IDPhys3  *IDMTask;

#endif  /* NoGlobals */
