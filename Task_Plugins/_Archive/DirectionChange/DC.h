/*
 *  DC.h
 *  DirectionChange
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

//enum {kAttend0 = 0, kAttend1, kLocations};
enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kAuto = 0, kManual};
enum {kRewardFixed = 0, kRewardVariable};
enum {kNullStim = 0, kValidStim, kTargetStim, kFrontPadding, kBackPadding};

#define		kMaxDirChanges			12

typedef struct {
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value (i.e., direction change in degree)
	float   minValue;			// minimum stimulus value
} StimParams;


typedef struct StimDesc {
	long	index;
	long	stimOnFrame;
	long	stimOffFrame;
	short	center;
	short	surround;
	float	contrastPC;
	float	speedDPS;
	float	directionDeg;
	float	directionChangeDeg;
	short	nSurround;
	float	surDistanceDeg;
	float	surDirectionDeg;
	float	surContrastPC;
} StimDesc;

typedef struct TrialDesc {
	BOOL	catchTrial;
	long	numStim;
	long	targetIndex;
	long	targetOnTimeMS;				// time from first stimulus (start of stimlist) to the target
	long	targetDirChangeIndex;
	float	stimulusSpeed;
	float	directionDeg;
	float	directionChangeDeg;
	float	contrastPC;
	float	targetDirectionDeg;
	short	nSurround;
	float	surDistanceDeg;
	float	surContrastPC;
} TrialDesc;

typedef struct BlockStatus {
	long	changes;
	float	directionChangeDeg[kMaxDirChanges];
	float	repetitions[kMaxDirChanges];
	long	repetitionsDone[kMaxDirChanges];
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

typedef struct {
	float factorK;
	float factorX;
	float factorC;
	float surDistFactor;
} GaborScaling;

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
	float	surDistanceDeg;
	float	surContrastPC;
	long	changeScale;
	long	directionChanges;
	float	maxChangeDeg;
	float	minChangeDeg;
	long	changeRemains;
	GaborScaling	gaborScaling;
} StimSetting;


#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *DCAcquireMSKey;
extern NSString *DCBlockLimitKey;
extern NSString *DCBreakPunishMSKey;
extern NSString *DCCatchTrialPCKey;
extern NSString *DCCatchTrialMaxPCKey;
extern NSString *DCCueMSKey;
extern NSString *DCChageScaleKey;
extern NSString *DCDoSoundsKey;
extern NSString *DCFixateKey;
extern NSString *DCFixateMSKey;
extern NSString *DCFixGraceMSKey;
extern NSString *DCFixJitterPCKey;
extern NSString *DCFixWindowWidthDegKey;
extern NSString *DCIntertrialMSKey;
extern NSString *DCMaxTargetMSKey;
extern NSString *DCMinTargetMSKey;
extern NSString *DCMeanTargetMSKey;
extern NSString *DCNontargetContrastPCKey;
//extern NSString *DCNumInstructTrialsKey;
extern NSString *DCRespSpotSizeDegKey;
extern NSString *DCRespTimeMSKey;
extern NSString *DCRespWindowWidthDegKey;
extern NSString *DCRewardMSKey;
extern NSString *DCRewardScheduleKey;
extern NSString *DCSaccadeTimeMSKey;
extern NSString *DCStimDistributionKey;
extern NSString *DCStimRepsPerBlockKey;
extern NSString *DCStimulusSpeedHzKey;
extern NSString *DCTooFastMSKey;

// Stimulus settings dialog

extern NSString *DCInterstimMSKey;
extern NSString *DCInterstimJitterPCKey;
extern NSString *DCStimDurationMSKey;
extern NSString *DCStimJitterPCKey;
extern NSString *DCStimLeadMSKey;
extern NSString *DCChangeScaleKey;
extern NSString *DCDirectionChangesKey;
extern NSString *DCMaxDirChangeDegKey;
extern NSString *DCMinDirChangeDegKey;
extern NSString *DCChangeRemainKey;
extern NSString *DCChangeArrayKey;

extern NSString *DCEccentricityDegKey;
extern NSString *DCKdlPhiDegKey;
extern NSString *DCKdlThetaDegKey;
extern NSString *DCDirectionDegKey;
extern NSString *DCPolarAngleDegKey;
extern NSString *DCRadiusDegKey;
extern NSString *DCSeparationDegKey;
extern NSString *DCSpatialFreqCPDKey;
extern NSString *DCSpatialPhaseDegKey;
extern NSString *DCTemporalFreqHzKey;
extern NSString *DCNumSurStimKey;
extern NSString *DCSurroundRadiusDegKey;
extern NSString *DCSurroundContrastPCKey;
extern NSString *DCContrastPCKey;

extern NSString *DCChangeKey;
extern NSString *DCRepetitionsKey;

// Gabor Scaling Dialog
extern NSString *DCGaborScaleKey;
extern NSString *DCGaborScalingKKey;
extern NSString *DCGaborScalingXKey;
extern NSString *DCGaborScalingCKey;
extern NSString *DCSurDistFactorKey;

extern NSString *DCGaborSigmaDegKey;
extern NSString	*DCGaborSpatialFreqCPDKey;

// arg for randUnitInterval()
long		argRand;

#import "DCStimuli.h"

BlockStatus						blockStatus;
BehaviorSetting					behaviorSetting;
BOOL							brokeDuringStim;
BOOL							resetFlag;
LLScheduleController			*scheduler;
DCStimuli						*stimuli;

#endif

LLTaskPlugIn					*task;


