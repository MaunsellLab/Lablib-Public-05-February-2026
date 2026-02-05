/*
 *  CR.h
 *  Criterion
 *
 *  Copyright (c) 2006. All rights reserved.
 *
 */

#ifdef MAIN
#define EXTERN
#else
#define EXTERN	extern 
#endif

#define kPI          		(atan(1) * 4)
#define k2PI         		(atan(1) * 4 * 2)
#define kRadiansPerDeg      (kPI / 180.0)
#define kDegPerRadian		(180.0 / kPI)

// The following should be changed to be unique for each application

enum {kAttend0 = 0, kAttend1, kLocations};
enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kLeftArrowKey = 123, kRightArrowKey, kDownArrowKey, kUpArrowKey};
enum {kRewardFixed = 0, kRewardVariable};
enum {kNullStim = 0, kValidStim, kTargetStim, kFrontPadding, kBackPadding};
enum {kMyEOTCorrect = 0, kMyEOTMissed, kMyEOTEarlyToValid, kMyEOTEarlyToInvalid, kMyEOTBroke,
				kMyEOTIgnored, kMyEOTQuit, kMyEOTTypes};

#define		kMaxOriChanges			12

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
	float	orientationChangeDeg;
} StimDesc;

typedef struct TrialDesc {
	BOOL	instructTrial;
    BOOL    primingTrial;
	BOOL	validTrial;
	BOOL	catchTrial;
    long    rewardMS;
	long	attendLoc;
	long	correctLoc;
	long	numStim;
	long	targetIndex;				// index (count) of target in stimulus sequence
	long	targetOnTimeMS;				// time from first stimulus (start of stimlist) to the target
	long	orientationChangeIndex;
	float	orientationChangeDeg;
} TrialDesc;

typedef struct BlockStatus {
	long	changes;
	float	orientationChangeDeg[kMaxOriChanges];
	long	validReps[kMaxOriChanges];
	long	validRepsDone[kMaxOriChanges];
	long	validReward[kMaxOriChanges];
	long	invalidReps[kMaxOriChanges];
	long	invalidRepsDone[kMaxOriChanges];
	long	invalidReward[kMaxOriChanges];
	long	instructDone;			// number of instruction trials left to do
	long	instructTrials;			// number of instruction trials left to do
    long    validPrimingDone;
    long    validPrimingTrials;
    long    invalidPrimingDone;
    long    invalidPrimingTrials;
	long	sidesDone;				// number of sides (out of kLocations) done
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

extern NSString *CRAcquireMSKey;
extern NSString *CRBlockLimitKey;
extern NSString *CRBreakPunishMSKey;
extern NSString *CRCatchRewardMSKey;
extern NSString *CRCatchTrialPCKey;
extern NSString *CRCueMSKey;
extern NSString *CRChageScaleKey;
extern NSString *CRDoSoundsKey;
extern NSString *CREyeToUseKey;
extern NSString *CRFixateKey;
extern NSString *CRFixateMSKey;
extern NSString *CRFixGraceMSKey;
extern NSString *CRFixJitterPCKey;
extern NSString *CRFixWindowWidthDegKey;
extern NSString *CRIntertrialMSKey;
extern NSString *CRInstructionTrialsKey;
extern NSString *CRInvalidFAStimPunishMSKey;
extern NSString *CRInvalidFATimePunishMSKey;
extern NSString *CRInvalidMissTimePunishMSKey;
extern NSString *CRInvalidPrimingTrialsKey;
extern NSString *CRMaxTargetMSKey;
extern NSString *CRMinTargetMSKey;
extern NSString *CRMeanTargetMSKey;
extern NSString *CRNontargetContrastPCKey;
extern NSString *CRRespSpotSizeDegKey;
extern NSString *CRRespTimeMSKey;
extern NSString *CRRespWindowWidthDegKey;
extern NSString *CRSaccadeTimeMSKey;
extern NSString *CRSpeakRewardKey;
extern NSString *CRStimDistributionKey;
extern NSString *CRStimPunishHzKey;
extern NSString *CRStimRepsPerBlockKey;
extern NSString *CRTooFastMSKey;
extern NSString *CRValidFAStimPunishMSKey;
extern NSString *CRValidFATimePunishMSKey;
extern NSString *CRValidMissTimePunishMSKey;
extern NSString *CRValidPrimingTrialsKey;

// Stimulus settings dialog

extern NSString *CRInterstimMSKey;
extern NSString *CRInterstimJitterPCKey;
extern NSString *CRStimDurationMSKey;
extern NSString *CRStimJitterPCKey;
extern NSString *CRChangeScaleKey;
extern NSString *CROrientationChangesKey;
extern NSString *CRMaxDirChangeDegKey;
extern NSString *CRMinDirChangeDegKey;
extern NSString *CRChangeRemainKey;
extern NSString *CRChangeArrayKey;

extern NSString *CRKdlPhiDegKey;
extern NSString *CRKdlThetaDegKey;
extern NSString *CRRadiusDegKey;
extern NSString *CRSeparationDegKey;
extern NSString *CRSpatialFreqCPDKey;
extern NSString *CRSpatialPhaseDegKey;
extern NSString *CRTemporalFreqHzKey;

extern NSString *CRChangeKey;
extern NSString *CRInvalidRepsKey;
extern NSString *CRInvalidRewardKey;
extern NSString *CRValidRepsKey;
extern NSString *CRValidRewardKey;

extern long		argRand;

#import "CRStimuli.h"
@class CRDigitalOut;

long					attendLoc;
BlockStatus             blockStatus;
BehaviorSetting         behaviorSetting;
BOOL                    brokeDuringStim;
CRDigitalOut            *digitalOut;
short                   keyCode;
BOOL                    resetFlag;
LLScheduleController    *scheduler;
CRStimuli               *stimuli;

#endif

LLTaskPlugIn            *task;


