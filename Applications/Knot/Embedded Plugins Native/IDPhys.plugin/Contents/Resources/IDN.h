/*
 *  IDN.h
 *  IDPhys
 *
 *  Copyright 2006-2024 All rights reserved.
 *
 */

@import AppKit;
#import <Lablib/LLStandardDataEvents.h>

#define kNumBases           2           // number of coherence bases in use
#define kNumEOTDisplayed    7           // number of trial end types displayed on line
#define kMaxCohStep         6           // max number of coherence steps

// The following should be changed to be unique for each application

typedef NS_ENUM (long, ExtendedEOTType) {kMyEOTCorrect = 0, kMyEOTWrong, kMyEOTEarlyCorrect, kMyEOTEarlyWrong,
    kMyEOTFailed, kMyEOTBroke, kMyEOTIgnored, kMyEOTQuit, kExtendedEOTTypes};
typedef NS_ENUM (long, LocType) {kDecTarget = 0, kIncTarget, kNumTargets};
typedef NS_ENUM (short, StepDir) {kDecTrial = 0, kIncTrial, kTrialTypes};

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
    float   baseCohPC[kNumBases];                           // base coherences
    long    numStepCoh[kNumBases];                          // number of steps from each base
    float   stepCohPC[kNumBases][kMaxCohStep];              // step endpoints for each base
    long    numRepsEachStep[kNumBases][kMaxCohStep];        // num reps each step for each base
    long    repsRemainingEachStep[kNumBases][kMaxCohStep];  // num reps remaining for each step for each base
    long    repsDoneInBlock;                                // reps done in current block
    long    repsPerBlock;                                   // number of reps in each block
    long    blocksDone;
    long    blockLimit;
} BlockStatus;

typedef struct TrialDesc {
    long    baseDurMS;
    long    stepDurMS;
    long    baseIndex;
    long    stepIndex;
    float   baseCohPC;
    float   stepCohPC;
    short   stepDir;
} TrialDesc;

#ifndef	NoGlobals

// Behavior settings dialog
#define kIDNAcquireMSKey            @"IDNAcquireMS"
#define kIDNBiasFactorKey           @"IDNBiasFactor"
#define kIDNBlockLimitKey           @"IDNBlockLimit"
#define kIDNDecTargetAziDegKey      @"IDN2FixAzimuthDeg"
#define kIDNDecTargetEleDegKey      @"IDN2FixElevationDeg"
#define kIDNDistractPCKey           @"IDNDistractPC"
#define kIDNEleCuePCKey             @"IDNEleCuePC"
#define kIDNErrorTimeoutMSKey       @"IDNErrorTimeoutMS"
#define kIDNFixateMSKey             @"IDNFixateMS"
#define kIDNFixateJitterPCKey       @"IDNFixateJitterPC"
#define kIDNFixWindowWidthDegKey    @"IDNFixWindowWidthDeg"
#define kIDNIncTargetAziDegKey      @"IDN1FixAzimuthDeg"
#define kIDNIncTargetEleDegKey      @"IDN1FixElevationDeg"
#define kIDNIntertrialMSKey         @"IDNIntertrialMS"
#define kIDNMissTimeoutMSKey        @"IDNMissTimeoutMS"
#define kIDNReactMSKey              @"IDNReactMS"
#define kIDNRespWindowWidthDegKey   @"IDNRespWindowWidthDeg"
#define kIDNSaccadeTimeMSKey        @"IDNSaccadeTimeMS"
#define kIDNSubjectNumberKey        @"IDNSubjectNumber"
#define kIDNTaskStatusKey           @"IDNTaskStatus"
#define kIDNTargetDelayMSKey        @"IDNTargetDelayMS"
#define kIDNTargetDisplayMSKey      @"IDNTargetDisplayMS"
#define kIDNWrongPunishMSKey        @"IDNWrongPunishMS"

// Stimulus Parameters
#define kIDNBaseCoh0PCKey           @"IDNBaseCoh0PC"
#define kIDNBaseCoh1PCKey           @"IDNBaseCoh1PC"
#define kIDNBaseDurMSKey            @"IDNBaseDurMS"
#define kIDNDotsAzimuthDegKey       @"IDNDotsAzimuthDeg"
#define kIDNDotsDirectionDegKey     @"IDNDotsDirectionDeg"
#define kIDNDotsElevationDegKey     @"IDNDotsElevationDeg"
#define kIDNNumSteps0Key            @"IDNNumSteps0"
#define kIDNNumSteps1Key            @"IDNNumSteps1"
#define kIDNScaleDotsKey            @"IDNScaleDots"
#define kIDNStep0ArrayKey           @"IDNStep0Array"
#define kIDNStep1ArrayKey           @"IDNStep1Array"
#define kIDNStepDurMSKey            @"IDNStepDurMS"

#import "IDPhys.h"
extern IDPhys               *task;

#endif  /* NoGlobals */
