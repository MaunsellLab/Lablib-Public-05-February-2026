/*
 *  DRF.h
 *  DotsRFMap
 *
 *  Copyright 2006-2023 All rights reserved.
 *
 */

@import AppKit;

// The following should be changed to be unique for each application

typedef NS_ENUM (long, DirType) {kPrefDir = 0, kNullDir, kNumDirTypes};
typedef NS_ENUM(short, StimType) {kFirstStimulus = 0, kTaskStimulus = 0, kMapStimulus, kStimuli};
typedef NS_ENUM (long, ChangeType) {kDecChange = 0, kIncChange, kNumChangeTypes};

enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kNullStim = 0, kValidStim, kTargetStim, kFrontPadding, kBackPadding};
enum {kMyEOTCorrect = 0, kMyEOTMissed, kMyEOTEarlyToValid, kMyEOTEarlyToInvalid, kMyEOTBroke, 
				kMyEOTIgnored, kMyEOTQuit, kMyEOTTypes};
enum {kTargetOnDigitOutCode = 0x0050, kFixOnDigitOutCode = 0x0090};

#define kMaxCohStep         6           // max number of coherence steps

typedef struct {
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value (i.e., direction change in degree)
	float   minValue;			// minimum stimulus value
} StimParams;

typedef struct StimDesc {
    short   stimType;
	long	stimIndex;
	long	sequenceIndex;
	long	stimOnFrame;
	long	stimOffFrame;
    long    frameRendered;
    long    frameRateHz;
	float	cohChangePC;
	float	azimuthDeg;
	float	elevationDeg;
	float	directionDeg;
	float	speedDPS;
	float	radiusDeg;
	long	azimuthIndex;
	long	elevationIndex;
	long	directionIndex;
	long	speedIndex;
	long	radiusIndex;
} StimDesc;

typedef struct TrialDesc {
	BOOL	instructTrial;
	BOOL	catchTrial;
    long    preStepMS;          // duration of the base coherence
    long    driftDirIndex;      // index of dot drift direction
    long    changeIndex;        // index of direction of coherence change
    long    stepIndex;          // index of coherence step to be used
    float   baseCohPC;          // base coherence
    float   stepCohPC;          // step coherence
    float   driftDirDeg;        // dot drift direction
} TrialDesc;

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

typedef struct MappingBlockStatus {
	long	stimDone;				// number of stim done in this block
	long	stimLimit;				// number of stim in block
	long	blocksDone;				// number of blocks completed
	long	blockLimit;				// number of blocks before stopping
} MappingBlockStatus;

typedef struct  MapParams {
    long    n;                      // number of different conditions
    float   minValue;               // smallest value tested
    float   maxValue;               // largest value tested
} MapParams;

typedef struct  MapSettings {
    MapParams    azimuthDeg;
    MapParams    elevationDeg;
    MapParams    directionDeg;
    MapParams    speedDPS;
    MapParams    radiusDeg;
} MapSettings;

// put parameters set in the behavior controller

typedef struct BehaviorSetting {
	long	blocks;
	long	intertrialMS;
	long	acquireMS;
	long	fixGraceMS;
	long	fixateMS;
	long	fixateJitterPC;
	long	responseTimeMS;
	long	tooFastMS;
	long	minSaccadeDurMS;
	long	breakPunishMS;
	long	rewardMS;
	float	fixWinWidthDeg;
	float	respWinWidthDeg;
} BehaviorSetting;

// put parameters set in the Stimulus controller

typedef struct StimSetting {
	long	stimDurationMS;
	long	stimDurJitterPC;
	long	interStimMS;
	long	interStimJitterPC;
	long	stimLeadMS;
	float	stimSpeedHz;
	long	stimDistribution;
	long	minTargetOnTimeMS;
	long	meanTargetOnTimeMS;
	long	maxTargetOnTimeMS;
	float	eccentricityDeg;
	float	polarAngleDeg;
	float	driftDirectionDeg;
	float	contrastPC;
	short	numberOfSurrounds;
	long	changeScale;
	long	orientationChanges;
	float	maxChangeDeg;
	float	minChangeDeg;
	long	changeRemains;
} StimSetting;


#ifndef	NoGlobals

// Behavior settings dialog

#define kDRFAcquireMSKey            @"DRFAcquireMS"
#define kDRFAlphaTargetDetectionTaskKey @"DRFAlphaTargetDetectionTask"
#define kDRFChangeScaleKey          @"DRFChangeScale"
#define kDRFCatchTrialPCKey         @"DRFCatchTrialPC"
#define kDRFCatchTrialMaxPCKey      @"DRFCatchTrialMaxPC"
#define kDRFCueMSKey                @"DRFCueMS"
#define kDRFErrorTimeoutMSKey       @"DRFErrorTimeoutMS"
#define kDRFFixateMSKey             @"DRFFixateMS"
#define kDRFFixateOnlyKey           @"DRFFixateOnly"
#define kDRFFixJitterPCKey          @"DRFFixJitterPC"
#define kDRFFixWindowWidthDegKey    @"DRFFixWindowWidthDeg"
#define kDRFInstructionTrialsKey    @"DRFInstructionTrials"
#define kDRFIntertrialMSKey         @"DRFIntertrialMS"
#define kDRFMaxPreStimMSKey         @"DRFMaxPreStimMS"
#define kDRFMinPreStimMSKey         @"DRFMinPreStimMS"
#define kDRFMissTimeoutMSKey        @"DRFMissTimeoutMS"
#define kDRFMeanTargetMSKey         @"DRFMeanTargetMS"
#define kDRFNontargetContrastPCKey  @"DRFNontargetContrastPC"
#define kDRFReactMSKey              @"DRFReactMS"
#define kDRFRespSpotSizeDegKey      @"DRFRespSpotSizeDeg"
#define kDRFRespWindowWidthDegKey   @"DRFRespWindowWidthDeg"
#define kDRFRandTaskDotsDirectionKey @"DRFRandTaskDotsDirection"
#define kDRFSaccadeTimeMSKey        @"DRFSaccadeTimeMS"
#define kDRFSettingsCodeKey         @"DRFSettingsCode"
#define kDRFSpikeChannelKey         @"DRFSpikeChannel"
#define kDRFStimRepsPerBlockKey     @"DRFStimRepsPerBlock"
#define kDRFStimDistributionKey     @"DRFStimDistribution"
#define kDRFTaskStatusKey           @"DRFTaskStatus"

// Stimulus Parameters
#define kDRFBaseCohPCKey            @"DRFBaseCohPC"
#define kDRFBlockLimitKey           @"DRFBlockLimit"
#define kDRFCatchTrialsPCKey        @"DRFCatchTrialsPC"
#define kDRFChangeRemainKey         @"DRFChangeRemain"
#define kDRFChangeArrayKey          @"DRFChangeArray"
#define kDRFDecStepArrayKey         @"DRFDecStepArray"
#define kDRFFATimeoutMSKey          @"DRFFATimeoutMS"
#define kDRFIncStepArrayKey         @"DRFIncStepArray"
#define kDRFInstructTrialsKey       @"DRFInstructTrials"
#define kDRFInterstimJitterPCKey    @"DRFInterstimJitterPC"
#define kDRFInterstimMSKey          @"DRFInterstimMS"
#define kDRFMapInterstimDurationMSKey @"DRFMapInterstimDurationMS"
#define kDRFMappingBlocksKey        @"DRFMappingBlocks"
#define kDRFMapStimDurationMSKey    @"DRFMapStimDurationMS"
#define kDRFStimDurationMSKey       @"DRFStimDurationMS"
#define kDRFSpeedCueKey             @"DRFSpeedCue"
#define kDRFStimJitterPCKey         @"DRFStimJitterPC"
#define kDRFOrientationChangesKey   @"DRFOrientationChanges"
#define kDRFMaxDirChangeDegKey      @"DRFMaxDirChangeDeg"
#define kDRFMinDirChangeDegKey      @"DRFMinDirChangeDeg"
#define kDRFNumDecStepsKey          @"DRFNumDecSteps"
#define kDRFNumIncStepsKey          @"DRFNumIncSteps"
#define kDRFPrefDirDegKey           @"DRFPrefDirDeg"
#define kDRFStimTablesKey           @"DRFStimTables"
#define kDRFStimTableCountsKey      @"DRFStimTableCounts"
#define kDRFMapStimContrastPCKey    @"DRFMapStimContrastPC"
#define kDRFSpeedCueKey             @"DRFSpeedCue"
#define kDRFTargetAlphaKey          @"DRFTargetAlpha"
#define kDRFTargetRadiusKey         @"DRFTargetRadius"

#define kDRFHideTaskDotsKey        @"DRFHideTaskDots"
#define kDRFIncludeCatchTrialsinDoneListKey @"DRFIncludeCatchTrialsinDoneList"

// Visual Stimulus Parameters

#define kDRFSpatialPhaseDegKey      @"DRFSpatialPhaseDeg"
#define kDRFTemporalFreqHzKey       @"DRFTemporalFreqHz"

// Keys for change array

#define kDRFChangeKey               @"change"
#define kDRFValidRepsKey            @"validReps"
#define kDRFInvalidRepsKey          @"invalidReps"

extern long		argRand;

#import "DRFStimuli.h"
#import "DotsRFMap.h"

extern BehaviorSetting				behaviorSetting;
extern BOOL							resetFlag;
extern DotsRFMap                   *task;

#endif  /* NoGlobals */
