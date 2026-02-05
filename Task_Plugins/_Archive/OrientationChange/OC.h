/*
 *  OC.h
 *  OrientationChange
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

#define		kRewardBit		0x0001
#define		kStimCycleBit	0x0002
#define		kTargetBit      0x0004

// The following should be changed to be unique for each application

enum {kAttend0 = 0, kAttend1, kLocations};
enum {kOri = 0, kSF, kTasks};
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
	long	numChanges[kTasks];
	float	changes[kTasks][kMaxChanges];
	float	validReps[kTasks][kMaxChanges];
	long	validRepsDone[kTasks][kMaxChanges];
	float	invalidReps[kTasks][kMaxChanges];
	long	invalidRepsDone[kTasks][kMaxChanges];
    long    taskType;
	long	attendLoc;
	long	instructDone;			// number of instruction trials done
	long	instructTrials;			// number of instruction trials to do
	long	sidesDone;				// number of sides (out of kLocations) done
    long    tasksDone;               // number of tasks (ori or SF) done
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

extern NSString *OCAcquireMSKey;
extern NSString *OCBlockLimitKey;
extern NSString *OCBreakPunishMSKey;
extern NSString *OCCatchTrialPCKey;
extern NSString *OCCueMSKey;
extern NSString *OCCueInstructMSKey;
extern NSString *OCChageScaleKey;
extern NSString *OCDoSoundsKey;
extern NSString *OCDriftAllowedDegKey;
extern NSString *OCFixateKey;
extern NSString *OCFixateMSKey;
extern NSString *OCFixGraceMSKey;
extern NSString *OCFixJitterPCKey;
extern NSString *OCFixWindowWidthDegKey;
extern NSString *OCIntertrialMSKey;
extern NSString *OCInstructionTrialsKey;
extern NSString *OCInvalidRewardFactorKey;
extern NSString *OCMaxTargetMSKey;
extern NSString *OCMeanTargetMSKey;
extern NSString *OCMinTargetMSKey;
extern NSString *OCNontargetContrastPCKey;
extern NSString *OCPrestimMSKey;
extern NSString *OCRespSpotSizeDegKey;
extern NSString *OCRespTimeMSKey;
extern NSString *OCRespWindowWidthDegKey;
extern NSString *OCRewardMSKey;
extern NSString *OCRewardOrientationFactorKey;
extern NSString *OCRewardSplitPCKey;
extern NSString *OCRewardTimeFactorKey;
extern NSString *OCSaccadeTimeMSKey;
extern NSString *OCStimDistributionKey;
extern NSString *OCStimRepsPerBlockKey;
extern NSString *OCTooFastMSKey;

// Stimulus settings dialog

extern NSString *OCStimDurationMSKey;
extern NSString *OCStimJitterPCKey;
extern NSString *OCChangeDirScaleKey;
extern NSString *OCChangeSFScaleKey;
extern NSString *OCOriChangesKey;
extern NSString *OCMaxDirChangeDegKey;
extern NSString *OCMaxSFChangeCPDKey;
extern NSString *OCMinDirChangeDegKey;
extern NSString *OCMinSFChangeCPDKey;
extern NSString *OCChangeRemainKey;
extern NSString *OCChangeDirArrayKey;
extern NSString *OCChangeSFArrayKey;
extern NSString *OCSFChangesKey;

extern NSString *OCDistContrastPCKey;
extern NSString *OCKdlPhiDegKey;
extern NSString *OCKdlThetaDegKey;
extern NSString *OCRadiusDegKey;
extern NSString *OCSeparationDegKey;
extern NSString *OCSpatialFreqCPDKey;
extern NSString *OCSpatialPhaseDegKey;
extern NSString *OCTemporalFreqHzKey;

extern NSString *OCChangeKey;
extern NSString *OCInvalidRepsKey;
extern NSString *OCValidRepsKey;

extern long		argRand;

#import "OCStimuli2.h"
#import "OCEyeLinkXYController.h"
@class OCDigitalOut;

extern BlockStatus				blockStatus;
extern BehaviorSetting			behaviorSetting;
extern BOOL                     brokeDuringStim;
extern OCDigitalOut             *digitalOut;
extern OCEyeLinkXYController	*eyeLinkXYController;			// binocular eye position display
extern short                    keyboardDetect;
extern BOOL                     resetFlag;
extern LLNormDist               *rewardAverage;
extern LLScheduleController     *scheduler;
extern OCStimuli2				*stimuli;

#endif

extern LLTaskPlugIn             *task;


