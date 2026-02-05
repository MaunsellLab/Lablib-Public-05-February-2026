/*
 *  IDK.h
 *  IDKernel
 *
 *  Copyright 2006-2026 All rights reserved.
 *
 */

@import AppKit;
#import <Lablib/LLStandardDataEvents.h>

#define kMaxCohStep     6           // max number of coherence steps

// The following should be changed to be unique for each application

typedef NS_ENUM (long, ChangeType) {kDecChange = 0, kIncChange, kNumChangeTypes};
typedef NS_ENUM (long, DotsSide) {kRFDots = 0, kOppDots, kNumSides};
typedef NS_ENUM (long, NoiseType) {kNoCohNoise = 0, kCohNoise, kNumCohNoiseTypes};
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
    long    baseCohPC;                                              // base coherence for current block
    long    baseCohs[kNumChangeTypes];                              // base coherences for decs and inc
    long    numInstructTrials;                                      // number of instruction trials
    long    numSteps[kNumChangeTypes];                              // number of steps from each change type
    long    stepCohPC[kNumChangeTypes][kMaxCohStep];                // step endpoints for each change type
    BOOL    cohNoise[kNumChangeTypes][kMaxCohStep];                 // coherence noise for each change type
    long    cohNoisePC;                                             // amplitude of the noise coherence pulses
    long    cohNoiseFrameMS;                                        // duraction of the noise coherence pulses
    long    numRepsEachBlock[kNumChangeTypes][kMaxCohStep];         // num reps each step/coh
    long    repsRemainingInBlock[kNumChangeTypes][kMaxCohStep];     // num reps remaining each type
    long    repsPerBlock[kNumChangeTypes];                          // number of reps in each block
    long    repsDoneThisBlock[kNumChangeTypes];                     // num reps done of each type
    long    changeType;                                             // currently selected change type
    long    changesDone;                                            // number of change types completed in block
    long    instructDone;                                           // number of instruction trials done
    long    blocksDone;
    long    blockLimit;
} BlockStatus;

typedef struct TrialDesc {
    BOOL        instructTrial;      // instruction trial
    DotsSide    changeSide;         // side on which the change occurs
    long        preStepMS;          // duration of the base coherence
    long        stepMS;             // duration of the step coherence
    long        targetDelayMS;      // delay from step end to target onset
    ChangeType  changeIndex;        // index of sign of coherence change (inc/dec)
    long        stepIndex;          // index of coherence step to be used
    BOOL        cohNoise;           // flag for coherence noise
    long        baseCohPC;          // base coherence
    long        stepCohPC;          // step coherence
    float       cohNoisePC;         // dot coherence noise
    long        cohNoiseFrameMS;    // duraction of the noise coherence pulses
} TrialDesc;

#ifndef	NoGlobals

// Behavior settings dialog
#define kIDKAcquireMSKey            @"IDKAcquireMS"
#define kIDKBiasPersistKey          @"IDKBiasPersist"
#define kIDKBlockLimitKey           @"IDKBlockLimit"
#define kIDKCorrectBiasKey          @"IDKCorrectBias"
#define kIDKErrorTimeoutMSKey       @"IDKErrorTimeoutMS"
#define kIDKFixateMSKey             @"IDKFixateMS"
#define kIDKFixateJitterPCKey       @"IDKFixateJitterPC"
#define kIDKFixWindowWidthDegKey    @"IDKFixWindowWidthDeg"
#define kIDKIncTargetAziDegKey      @"IDK1FixAzimuthDeg"
#define kIDKIncTargetEleDegKey      @"IDK1FixElevationDeg"
#define kIDKIntertrialMSKey         @"IDKIntertrialMS"
#define kIDKMissTimeoutMSKey        @"IDKMissTimeoutMS"
#define kIDKReactMSKey              @"IDKReactMS"
#define kIDKResetCohStepsKey        @"IDKResetCohSteps"
#define kIDKRespWindowWidthDegKey   @"IDKRespWindowWidthDeg"
#define kIDKRewardAdjustPCKey       @"IDKRewardAdjustPC"
#define kIDKSaccadeTimeMSKey        @"IDKSaccadeTimeMS"
#define kIDKTargetDelayMSKey        @"IDKTargetDelayMS"
#define kIDKTargetJitterPCKey       @"IDKTargetJitterPC"
#define kIDKTargetViewMSKey         @"IDKTargetViewMS"
#define kIDKTaskStatusKey           @"IDKTaskStatus"
#define kIDKWrongPunishMSKey        @"IDKWrongPunishMS"

// Stimulus Parameters
#define kIDKCohDecStepArrayKey      @"IDKCohDecStepArray"
#define kIDKCohIncStepArrayKey      @"IDKCohIncStepArray"
#define kIDKCohNoisePCKey           @"IDKCohNoisePC"
#define kIDKCohNoiseFrameMSKey      @"IDKCohNoiseFrameMS"
#define kIDKDecBaseCohPCKey         @"IDKDecBaseCohPC"
#define kIDKDecSpeedCueKey          @"IDKDecSpeedCue"
#define kIDKDotsAziDegKey           @"IDKRFDotsAzimuthDeg"
#define kIDKDotsDensityKey          @"IDKRFDotsDensity"
#define kIDKDotsDiameterDegKey      @"IDKRFDotsDotDiameterDeg"
#define kIDKDotsEleDegKey           @"IDKRFDotsElevationDeg"
#define kIDKDotsRadiusDegKey        @"IDKRFDotsRadiusDeg"
#define kIDKIncBaseCohPCKey         @"IDKIncBaseCohPC"
#define kIDKIncSpeedCueKey          @"IDKIncSpeedCue"
#define kIDKInstructTrialsKey       @"IDKInstructTrials"
#define kIDKPreStepMSKey            @"IDKPreStepMS"
#define kIDKNumCohDecStepsKey       @"IDKNumCohDecSteps"
#define kIDKNumCohIncStepsKey       @"IDKNumCohIncSteps"
#define kIDKPrefDirDegKey           @"IDKPrefDirDeg"
#define kIDKScaleDotsKey            @"IDKScaleDots"
#define kIDKStepMSKey               @"IDKStepMS"
#define kIDKWrongDotsAlphaKey       @"IDKWrongDotsAlpha"
#define kIDKWrongTargetAlphaKey     @"IDKWrongTargetAlpha"

#import "IDKernel.h"
extern IDKernel  *IDKTask;

#endif  /* NoGlobals */
