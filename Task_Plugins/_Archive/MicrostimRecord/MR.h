/*
 *  MR.h
 *  MicrostimRecord
 *
 *  Copyright (c) 2006. All rights reserved.
 *
 */

#import "MRITC18StimTrainDevice.h"

#define kPI          		(atan(1) * 4)
#define k2PI         		(atan(1) * 4 * 2)
#define kRadiansPerDeg      (kPI / 180.0)
#define kDegPerRadian		(180.0 / kPI)

// The following should be changed to be unique for each application

enum {kAttend0 = 0, kAttend1, kLocations};
enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kAuto = 0, kManual};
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
	long	gaborDurationMS;
	long	elecDurationMS;
	long	elecOffsetMS;
	long	pulseIndex;
	float	frequencyHz;
	long	currentIndex;
	float	currentUA;
} TrialDesc;

typedef struct BlockStatus {
	long	numPulses;
	long	numCurrents;
	long	stimDone;
	long	blocksDone;				// number of blocks completed
	long	blockLimit;				// number of blocks before stopping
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

extern NSString *MRAcquireMSKey;
extern NSString *MRBlockLimitKey;
extern NSString *MRBreakPunishMSKey;
extern NSString *MRDoSoundsKey;
extern NSString *MRFixateKey;
extern NSString *MRFixateMSKey;
extern NSString *MRFixGraceMSKey;
extern NSString *MRFixJitterPCKey;
extern NSString *MRFixWindowWidthDegKey;
extern NSString *MRIntertrialMSKey;
extern NSString *MRRewardMSKey;

// Stimulus settings dialog

extern NSString *MRStimDurationMSKey;
extern NSString *MRStimJitterPCKey;

extern NSString *MRKdlPhiDegKey;
extern NSString *MRKdlThetaDegKey;
extern NSString *MRRadiusDegKey;
extern NSString *MRSpatialFreqCPDKey;
extern NSString *MRSpatialPhaseDegKey;
extern NSString *MRTemporalFreqHzKey;

// Electrical Stimulus Parameters

extern NSString *MRMinCurrentAmpUAKey;
extern NSString *MRMaxCurrentAmpUAKey;
extern NSString *MRNumCurrentAmpKey;
extern NSString *MRMinElecPulsesKey;
extern NSString *MRMaxElecPulsesKey;
extern NSString *MRNumElecPulsesKey;

extern NSString *MRElecDurationMSKey;
extern NSString *MRElecOffsetMSKey;
extern NSString *MRIntervalMSKey;
extern NSString *MRPulseWidthUSKey;
extern NSString *MRUAPerVKey;

long		argRand;

#import "MRStimuli.h"
@class MRITC18StimTrainDevice;

BehaviorSetting					behaviorSetting;
BOOL							brokeDuringStim;
BOOL							resetFlag;
LLScheduleController			*scheduler;
MRStimuli						*stimuli;
MRITC18StimTrainDevice			*stimTrainDevice;			// Device for electrical stimulation 
LLTrialBlock					*trialBlock;
#endif

LLTaskPlugIn					*task;


