/*
 *  IDO.h
 *  IDPhys2
 *
 *  Copyright 2006-2024 All rights reserved.
 *
 */

@import AppKit;
#import <Lablib/LLStandardDataEvents.h>

#define kMaxCohStep         6           // max number of coherence steps

// The following should be changed to be unique for each application

typedef NS_ENUM (long, DirType) {kPrefDir = 0, kNullDir, kNumDirTypes};
typedef NS_ENUM (long, ChangeType) {kDecChange = 0, kIncChange, kNumChangeTypes};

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
    float   baseCohPC;                                              // base coherence
    long    numInstructTrials;                                      // number of instruction trials
    long    catchPC;                                                // percent of catch trials
    long    numStepCoh[kNumChangeTypes];                            // number of steps from each change type
    float   stepCohPC[kNumChangeTypes][kMaxCohStep];                // step endpoints for each change type
    long    numRepsEachStep[kNumChangeTypes][kMaxCohStep];          // num reps each step for each change type
    long    repsRemainingEachStep[kNumChangeTypes][kMaxCohStep];    // num reps remaining per step per change type
    long    repsPerChangeType[kNumChangeTypes];                     // number of reps in each block
    long    repsDoneOfChangeType[kNumChangeTypes];                  // num reps done of each type
    long    driftDirType;                                           // currently selected drift direction type
    long    changeType;                                             // currently selected change type
    long    instructDone;                                           // number of instruction trials done
    long    changesDone;                                            // number of change types completed in block
    long    driftDirsDone;                                          // number of drift directions done in block
    long    blocksDone;
    long    blockLimit;
} BlockStatus;

typedef struct TrialDesc {
    BOOL    instructTrial;      // instruction trial
    BOOL    catchTrial;         // catch trial
    long    preStepMS;          // duration of the base coherence
    long    driftDirIndex;      // index of dot drift direction
    long    changeIndex;        // index of direction of coherence change
    long    stepIndex;          // index of coherence step to be used
    float   baseCohPC;          // base coherence
    float   stepCohPC;          // step coherence
    float   driftDirDeg;        // dot drift direction
} TrialDesc;

#ifndef	NoGlobals

// Behavior settings dialog
#define kIDOAcquireMSKey            @"IDOAcquireMS"
#define kIDOBlockLimitKey           @"IDOBlockLimit"
#define kIDOCatchTrialsPCKey        @"IDOCatchTrialsPC"
#define kIDOErrorTimeoutMSKey       @"IDOErrorTimeoutMS"
#define kIDOFATimeoutMSKey          @"IDOFATimeoutMS"
#define kIDOFixateMSKey             @"IDOFixateMS"
#define kIDOFixateJitterPCKey       @"IDOFixateJitterPC"
#define kIDOFixWindowWidthDegKey    @"IDOFixWindowWidthDeg"
#define kIDOIncTargetAziDegKey      @"IDO1FixAzimuthDeg"
#define kIDOIncTargetEleDegKey      @"IDO1FixElevationDeg"
#define kIDOIntertrialMSKey         @"IDOIntertrialMS"
#define kIDOMissTimeoutMSKey        @"IDOMissTimeoutMS"
#define kIDOReactMSKey              @"IDOReactMS"
#define kIDORepeatFATrialsKey          @"IDORepeatFATrials"
#define kIDORespWindowWidthDegKey   @"IDORespWindowWidthDeg"
#define kIDOSaccadeTimeMSKey        @"IDOSaccadeTimeMS"
#define kIDOSubjectNumberKey        @"IDOSubjectNumber"
#define kIDOTargetViewMSKey         @"IDOTargetViewMS"
#define kIDOTaskStatusKey           @"IDOTaskStatus"

// Stimulus Parameters
#define kIDOBaseCohPCKey            @"IDOBaseCohPC"
#define kIDOCatchTrialsPCKey        @"IDOCatchTrialsPC"
#define kIDODecStepArrayKey         @"IDODecStepArray"
#define kIDODisplayFAStimKey        @"IDODisplayFAStim"
#define kIDODotsAzimuthDegKey       @"IDODotsAzimuthDeg"
#define kIDODotsElevationDegKey     @"IDODotsElevationDeg"
#define kIDOIncStepArrayKey         @"IDOIncStepArray"
#define kIDOInstructTrialsKey       @"IDOInstructTrials"
#define kIDOMaxPreStimMSKey         @"IDOMaxPreStimMS"
#define kIDOMeanPreStimMSKey        @"IDOMeanPreStimMS"
#define kIDOMinPreStimMSKey         @"IDOMinPreStimMS"
#define kIDONumDecStepsKey          @"IDONumDecSteps"
#define kIDONumIncStepsKey          @"IDONumIncSteps"
#define kIDOPrefDirDegKey           @"IDOPrefDirDeg"
#define kIDOScaleDotsKey            @"IDOScaleDots"
#define kIDOSpeedCueKey             @"IDOSpeedCue"
#define kIDOStepDistKey             @"IDOStepDist"

#import "IDPhys2.h"
extern IDPhys2               *task;

#endif  /* NoGlobals */
