/*
 *  IDP.h
 *  IDPsych
 *
 *  Copyright 2006-2026 All rights reserved.
 *
 */

@import AppKit;
#import <Lablib/LLStandardDataEvents.h>

#define kMaxNumEOTDisplayed    6

// The following should be changed to be unique for each application

typedef NS_ENUM (long, LocType) {kDotsLeft = 0, kDotsRight, kNumLocations};
typedef NS_ENUM (short, StairType) {kLRStair = 0, kLStair, kRStair, kStairTypes};
typedef NS_ENUM (short, StepDir) {kDecTrial = 0, kIncTrial, kTrialTypes};
typedef NS_ENUM (short, CohTaskMode) {kDecTaskMode = 0, kIncTaskMode, kBothTaskMode, kCohTaskModes};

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

typedef struct TrialDesc {
    CohTaskMode taskMode;
    StairType stairType;
    StepDir stepDir;
    float   threshStepsPC;
    long    changeLoc;
    long    baseDurMS;
    long    stepDurMS;
    float   baseCohPC;
    float   stepCohPC;
} TrialDesc;

#ifndef	NoGlobals

// Behavior settings dialog
#define kIDPAcquireMSKey            @"IDPAcquireMS"
#define kIDPErrorTimeoutMSKey       @"IDPErrorTimeoutMS"
#define kIDPFixateMSKey             @"IDPFixateMS"
#define kIDPFixWindowWidthDegKey    @"IDPFixWindowWidthDeg"
#define kIDPIntertrialMSKey         @"IDPIntertrialMS"
#define kIDPLimitStepPCKey          @"IDPLimitStepPC"
#define kIDPLimitTrialsKey          @"IDPLimitTrials"
#define kIDPMissTimeoutMSKey        @"IDPMissTimeoutMS"
#define kIDPReactMSKey              @"IDPReactMS"
#define kIDPRespWindowWidthDegKey   @"IDPRespWindowWidthDeg"
#define kIDPSaccadeTimeMSKey        @"IDPSaccadeTimeMS"
#define kIDPTaskStatusKey           @"IDPTaskStatus"

// Stimulus Parameters
#define kIDPBaseCohPCKey            @"IDPBaseCohPC"
#define kIDPBaseDurMSKey            @"IDPBaseDurMS"
#define kIDPCohTaskModeKey          @"IDPCohTaskMode"
#define kIDPCurrLDecCohStepPCKey    @"IDPCurrLDecCohStepPC"
#define kIDPCurrRDecCohStepPCKey    @"IDPCurrRDecCohStepPC"
#define kIDPCurrLRDecCohStepPCKey   @"IDPCurrLRDecCohStepPC"
#define kIDPCurrLIncCohStepPCKey    @"IDPCurrLIncCohStepPC"
#define kIDPCurrRIncCohStepPCKey    @"IDPCurrRIncCohStepPC"
#define kIDPCurrLRIncCohStepPCKey   @"IDPCurrLRIncCohStepPC"
#define kIDPDotsDirectionDegKey     @"IDPDotsDirectionDeg"
#define kIDPFixedStartCohKey        @"IDPFixedStartCoh"
#define kIDPFixedStartCohStepPCKey  @"IDPFixedStartCohStepPC"
#define kIDPJointStairsKey          @"IDPJointStairs"
#define kIDPMaxCohStepPCKey         @"IDPMaxCohStepPC"
#define kIDPMinCohStepPCKey         @"IDPMinCohStepPC"
#define kIDPRandomDriftDirKey       @"IDPRandomDriftDir"
#define kIDPRevBeforeChangeStepKey  @"IDPRevBeforeChangeStep"
#define kIDPStepDurMSKey            @"IDPStepDurMS"
#define kIDPStepChangeFactorKey     @"IDPStepChangeFactor"

#import "IDPsych.h"
extern IDPsych              *task;

#endif  /* NoGlobals */
