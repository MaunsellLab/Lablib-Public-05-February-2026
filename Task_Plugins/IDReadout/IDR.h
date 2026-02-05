/*
 *  IDR.h
 *  IDReadout
 *
 *  Copyright 2025-2026 All rights reserved.
 *
 */

@import AppKit;
#import <Lablib/LLStandardDataEvents.h>

#define kMaxCohStep     6           // max number of coherence steps

// The following should be changed to be unique for each application

typedef NS_ENUM (long, ChangeType) {kDecChange = 0, kIncChange, kNumChangeTypes};
typedef NS_ENUM (long, DotsSide) {kRFDots = 0, kOppDots, kNumSides};
typedef NS_ENUM (long, NoiseType) {kNoCohNoise = 0, kCohNoise, kNumCohNoiseTypes};
typedef NS_ENUM (long, StreamType) {kPrefType = 0, kProbeType, kNumStreamTypes};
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
    long    prefCohNoisePC;                                         // amplitude of pref noise coherence pulses
    long    probeCohNoisePC;                                        // amplitude of probe noise coherence pulses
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
    float       prefCohNoisePC;     // dot coherence noise
    float       probeCohNoisePC;    // dot coherence noise
    long        cohNoiseFrameMS;    // duration of the noise coherence pulses
} TrialDesc;

#ifndef	NoGlobals

// Behavior settings dialog
#define kIDRAcquireMSKey            @"IDRAcquireMS"
#define kIDRBiasPersistKey          @"IDRBiasPersist"
#define kIDRBlockLimitKey           @"IDRBlockLimit"
#define kIDRCorrectBiasKey          @"IDRCorrectBias"
#define kIDRErrorTimeoutMSKey       @"IDRErrorTimeoutMS"
#define kIDRFixateMSKey             @"IDRFixateMS"
#define kIDRFixateJitterPCKey       @"IDRFixateJitterPC"
#define kIDRFixWindowWidthDegKey    @"IDRFixWindowWidthDeg"
#define kIDRIncTargetAziDegKey      @"IDR1FixAzimuthDeg"
#define kIDRIncTargetEleDegKey      @"IDR1FixElevationDeg"
#define kIDRIntertrialMSKey         @"IDRIntertrialMS"
#define kIDRMissTimeoutMSKey        @"IDRMissTimeoutMS"
#define kIDRReactMSKey              @"IDRReactMS"
#define kIDRResetCohStepsKey        @"IDRResetCohSteps"
#define kIDRRespWindowWidthDegKey   @"IDRRespWindowWidthDeg"
#define kIDRRewardAdjustPCKey       @"IDRRewardAdjustPC"
#define kIDRSaccadeTimeMSKey        @"IDRSaccadeTimeMS"
#define kIDRTargetDelayMSKey        @"IDRTargetDelayMS"
#define kIDRTargetJitterPCKey       @"IDRTargetJitterPC"
#define kIDRTargetViewMSKey         @"IDRTargetViewMS"
#define kIDRTaskStatusKey           @"IDRTaskStatus"
#define kIDRWrongPunishMSKey        @"IDRWrongPunishMS"

// Stimulus Parameters
#define kIDRCohDecStepArrayKey      @"IDRCohDecStepArray"
#define kIDRCohIncStepArrayKey      @"IDRCohIncStepArray"
#define kIDRCohNoiseFrameMSKey      @"IDRCohNoiseFrameMS"
#define kIDRDecBaseCohPCKey         @"IDRDecBaseCohPC"
#define kIDRDecSpeedCueKey          @"IDRDecSpeedCue"
#define kIDRDotsAziDegKey           @"IDRRFDotsAzimuthDeg"
#define kIDRDotsDensityKey          @"IDRRFDotsDensity"
#define kIDRDotsDiameterDegKey      @"IDRRFDotsDotDiameterDeg"
#define kIDRDotsEleDegKey           @"IDRRFDotsElevationDeg"
#define kIDRDotsRadiusDegKey        @"IDRRFDotsRadiusDeg"
#define kIDRIncBaseCohPCKey         @"IDRIncBaseCohPC"
#define kIDRIncSpeedCueKey          @"IDRIncSpeedCue"
#define kIDRInstructTrialsKey       @"IDRInstructTrials"
#define kIDRNumCohDecStepsKey       @"IDRNumCohDecSteps"
#define kIDRNumCohIncStepsKey       @"IDRNumCohIncSteps"
#define kIDRPrefDirDegKey           @"IDRPrefDirDeg"
#define kIDRPrefCohNoisePCKey       @"IDRPrefCohNoisePC"
#define kIDRPreStepMSKey            @"IDRPreStepMS"
#define kIDRProbeCohNoisePCKey      @"IDRProbeCohNoisePC"
#define kIDRProbeDirDegKey          @"IDRProbeDirDeg"
#define kIDRScaleDotsKey            @"IDRScaleDots"
#define kIDRStepMSKey               @"IDRStepMS"
#define kIDRWrongDotsAlphaKey       @"IDRWrongDotsAlpha"
#define kIDRWrongTargetAlphaKey     @"IDRWrongTargetAlpha"

#import "IDReadout.h"
extern IDReadout  *IDRTask;

#endif  /* NoGlobals */
