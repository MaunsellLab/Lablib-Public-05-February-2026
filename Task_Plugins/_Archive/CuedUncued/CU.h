/*
 *  CU.h
 *  CuedUncued
 *
 *  Copyright (c) 2006. All rights reserved.
 *
 */

#define kPI          		(atan(1) * 4)
#define k2PI         		(atan(1) * 4 * 2)
#define kRadiansPerDeg      (kPI / 180.0)
#define kDegPerRadian		(180.0 / kPI)

#define		kRewardBit		0x0001
#define		kStimCycleBit	0x0002
#define		kTargetBit      0x0004

// The following should be changed to be unique for each application

enum {kLoc0 = 0, kLoc1, kLocations};
enum {kCue0 = 0, kCue1, kCueBoth, kCueTypes};
enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kAuto = 0, kManual};
enum {kRewardFixed = 0, kRewardVariable};
enum {kNullStim = 0, kValidStim, kTargetStim, kFrontPadding, kBackPadding};
enum {kMyEOTCorrect = 0, kMyEOTMissed, kMyEOTEarlyToValid, kMyEOTEarlyToInvalid, kMyEOTBroke, 
				kMyEOTIgnored, kMyEOTQuit, kMyEOTTypes};
enum {kTrialStartCode = 1, kFixOnCode, kFixateCode, kCueOnCode, kCueOffCode, kStimulusOnCode, kStimulusOffCode,
    kTargetOnCode, kSaccadeCode, kTrialEndCode};

#define		kMaxChanges			12
#define     kCueStates          6               // left, both (2x), left, right, both (2x), right

typedef struct {
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value (i.e., direction change in degree)
	float   minValue;			// minimum stimulus value
} StimParams;

typedef struct StimDesc {
	long	index;
	long	stimOnFrame;
	long	stimOffFrame;
	short	stim0Type;
	short	stim1Type;
	float	contrast0PC;
	float	contrast1PC;
	float	direction0Deg;
	float	direction1Deg;
	float	SF0CPD;
	float	SF1CPD;
	float	oriChangeDeg;
	float	SFChangeCPD;
} StimDesc;

typedef struct TrialDesc {
	BOOL	instructTrial;
	BOOL	validTrial;
	BOOL	catchTrial;
    long    taskType;
	long	attendLoc;
	long	correctLoc;
	long	numCycles;
	long	targetIndex;				// index (count) of cycle of target in stimulus sequence
	long	targetOnTimeMS;				// time from first stimulus (start of stimlist) to the target
	float	temporalFreqHz;
	long	framesPerCycle;
	long	changeIndex;
	float	change;
	long	rewardMS;
} TrialDesc;

typedef struct BlockStatus {
	long	numChanges;
	float	changes[kMaxChanges];
	float	validReps[kMaxChanges];
	long	validRepsDone[kMaxChanges];
	float	invalidReps[kMaxChanges];
	long	invalidRepsDone[kMaxChanges];
	long	attendLoc;
	long	instructDone;			// number of instruction trials done
	long	instructTrials;			// number of instruction trials to do
    long    cueState;               // which of the current cue states is active?
	long	cuesDone;				// number of sides (out of kLocations) done
	long	blockLimit;				// number of blocks before stopping
	long	blocksDone;				// number of blocks completed
} BlockStatus;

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
	long	rewardSchedule;
	long	rewardMS;
	float	fixWinWidthDeg;
	float	respWinWidthDeg;
} BehaviorSetting;

// put parameters set in the Stimulus controller

typedef struct StimSetting {
	float	temporalFreqHz;
	long	stimLeadMS;
	float	stimTFHz;
	long	stimDistribution;
	long	minTargetOnTimeMS;
	long	meanTargetOnTimeMS;
	long	maxTargetOnTimeMS;
	float	eccentricityDeg;
	float	polarAngleDeg;
	float	driftDirectionDeg;
	float	contrastPC;
	short	numberOfSurrounds;
	long	changeDirScale;
	long	dirChanges;
	float	maxDirChangeDeg;
	float	minDirChangeDeg;
	long	changeSFScale;
	long	SFChanges;
	float	maxSFChangeCPD;
	float	minSFChangeCPD;
	long	changeRemains;
} StimSetting;


#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *CUAcquireMSKey;
extern NSString *CUBlockLimitKey;
extern NSString *CUBreakPunishMSKey;
extern NSString *CUCatchTrialPCKey;
extern NSString *CUCueMSKey;
extern NSString *CUCueInstructMSKey;
extern NSString *CUChageScaleKey;
extern NSString *CUDoSoundsKey;
extern NSString *CUDriftAllowedDegKey;
extern NSString *CUFixateKey;
extern NSString *CUFixateMSKey;
extern NSString *CUFixGraceMSKey;
extern NSString *CUFixJitterPCKey;
extern NSString *CUFixWindowWidthDegKey;
extern NSString *CUIntertrialMSKey;
extern NSString *CUInstructionTrialsKey;
extern NSString *CUInvalidRewardFactorKey;
extern NSString *CUMaxTargetMSKey;
extern NSString *CUMeanTargetMSKey;
extern NSString *CUMinTargetMSKey;
extern NSString *CUNontargetContrastPCKey;
extern NSString *CUPrestimMSKey;
extern NSString *CURespSpotSizeDegKey;
extern NSString *CURespTimeMSKey;
extern NSString *CURespWindowWidthDegKey;
extern NSString *CURewardMSKey;
extern NSString *CURewardOrientationFactorKey;
extern NSString *CURewardSplitPCKey;
extern NSString *CURewardTimeFactorKey;
extern NSString *CUSaccadeTimeMSKey;
extern NSString *CUStimDistributionKey;
extern NSString *CUStimRepsPerBlockKey;
extern NSString *CUTooFastMSKey;

// Stimulus settings dialog

extern NSString *CUStimDurationMSKey;
extern NSString *CUStimJitterPCKey;
extern NSString *CUChangeDirScaleKey;
extern NSString *CUChangeSFScaleKey;
extern NSString *CUOriChangesKey;
extern NSString *CUMaxDirChangeDegKey;
extern NSString *CUMaxSFChangeCPDKey;
extern NSString *CUMinDirChangeDegKey;
extern NSString *CUMinSFChangeCPDKey;
extern NSString *CUChangeRemainKey;
extern NSString *CUChangeDirArrayKey;
extern NSString *CUChangeSFArrayKey;
extern NSString *CUSFChangesKey;

extern NSString *CUDistContrastPCKey;
extern NSString *CUKdlPhiDegKey;
extern NSString *CUKdlThetaDegKey;
extern NSString *CURadiusDegKey;
extern NSString *CUSeparationDegKey;
extern NSString *CUSpatialFreqCPDKey;
extern NSString *CUSpatialPhaseDegKey;
extern NSString *CUTemporalFreqHzKey;

extern NSString *CUChangeKey;
extern NSString *CUInvalidRepsKey;
extern NSString *CUValidRepsKey;

long		argRand;

#import "CUStimuli.h"
#import "CUEyeLinkXYController.h"
@class CUDigitalOut;

BlockStatus				blockStatus;
BehaviorSetting			behaviorSetting;
BOOL					brokeDuringStim;
CUDigitalOut			*digitalOut;
CUEyeLinkXYController	*eyeLinkXYController;			// binocular eye position display
short                   keyboardDetect;
BOOL					resetFlag;
LLNormDist              *rewardAverage;
LLScheduleController	*scheduler;
CUStimuli				*stimuli;

#endif

LLTaskPlugIn			*task;


