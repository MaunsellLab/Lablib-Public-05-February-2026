/*
 *  SD.h
 *  SignalDetection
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

enum Outcomes {kHit = 0, kFA, kMiss, kCR, kOutcomes};
enum {kAttend0 = 0, kAttend1, kLocations};
enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kLeftArrowKey = 123, kRightArrowKey, kDownArrowKey, kUpArrowKey};
enum {kRewardFixed = 0, kRewardVariable};
enum {kSampleStim = 0, kTest1Stim, kTest2Stim, kStimTypes};
enum {  kFixOnDigitOutCode = 0x0010,
        kFixateDigitOutCode = 0x0020,
        kStimulusOnDigitOutCode = 0x0030,
        kStimulusOffDigitOutCode = 0x0040,
        kSaccadeDigitOutCode = 0x0050,
        kTrialEndDigitOutCode = 0x0060,
        kTrialStartDigitOutCode = 0x0090};

#define		kMaxOriChanges			12

typedef struct {
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value (i.e., direction change in degree)
	float   minValue;			// minimum stimulus value
} StimParams;

typedef struct StimDesc {
	long	stimType;
	long	stimFrames;
	float	contrastPC[kLocations];
	float	directionDeg[kLocations];
    BOOL    isTarget[kLocations];
} StimDesc;

typedef struct TrialSide {
    long    oriIndices[kStimTypes];
    float   oriDegs[kStimTypes];
    float   oriChangeDeg;
} TrialSide;

typedef struct TrialDesc {
	BOOL        instructTrial;
	BOOL        validTrial;
    BOOL        decoyTrial;
    BOOL        matchTrial;
    BOOL        toBeRedone;
    long        rewardMS;
	long        attendLoc;
	long        correctLoc;
    TrialSide   trialSide[kLocations];
} TrialDesc;

typedef struct BlockStatus {
	long	numOri;
	float	orientationsDeg[kMaxOriChanges];
    long    validReps;
    long    invalidReps;
    long    repsDone;
    long    repsPerSide;
	long	validRepsRemaining[kMaxOriChanges][kMaxOriChanges];
    long    invalidRepsRemaining[2][2];
    long    validInstructTrials;
    long    invalidInstructTrials;
    long    validInstructDone;
    long    invalidInstructDone;
    long    validDecoyTrials;
    long    invalidDecoyTrials;
    long    validDecoyDone;
    long    invalidDecoyDone;
	long	sidesDone;				// number of sides (out of kLocations) done
	long	blockLimit;				// number of blocks before stopping
	long	blocksDone;				// number of blocks completed
    float   invalidChangeDeg;
} BlockStatus;

// put parameters set in the behavior controller

typedef struct BehaviorSetting {
	long	blocks;
	long	intertrialMS;
    long    intertrialJitterPC;
	long	acquireMS;
	long	fixGraceMS;
	long	fixateMS;
	long	fixateJitterPC;
	long	responseTimeMS;
	long	tooFastMS;
	long	minSaccadeDurMS;
	long	breakPunishMS;
    long    leftRewardPC;
	float	fixWinWidthDeg;
	float	respWinWidthDeg;
    float   trialsToBonus;
    float   validRewardAdjustmentMS;
    float   invalidRewardAdjustmentMS;
} BehaviorSetting;

// put parameters set in the Stimulus controller

typedef struct StimSetting {
	long	sampleMS;
    long    testMS;
    long	interstim1MS;
    long    interstim2MS;
    long	stimDurJitterPC;
	long	interstim1JitterPC;
    long    interstim2JitterPC;
	float	stimSpeedHz;
	float	eccentricityDeg;
	float	polarAngleDeg;
	float	driftDirectionDeg;
	float	contrastPC;
	short	numberOfSurrounds;
	long	changeScale;
	long	orientationChanges;
	float	maxChangeDeg;
	float	minChangeDeg;
    float   targetSpotAlpha;
} StimSetting;


#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *SDAcquireMSKey;
extern NSString *SDBlockLimitKey;
extern NSString *SDBreakPunishMSKey;
extern NSString *SDCountFAKay;
extern NSString *SDCueMSKey;
extern NSString *SDChageScaleKey;
extern NSString *SDDoSoundsKey;
extern NSString *SDEyeToUseKey;
extern NSString *SDFixateKey;
extern NSString *SDFixateMSKey;
extern NSString *SDFixGraceMSKey;
extern NSString *SDFixJitterPCKey;
extern NSString *SDFixWindowWidthDegKey;
extern NSString *SDIntertrialMSKey;
extern NSString *SDIntertrialJitterPCKey;
extern NSString *SDInvalidDecoyTrialsKey;
extern NSString *SDInvalidFAPunishMSKey;
extern NSString *SDInvalidInstructTrialsKey;
extern NSString *SDInvalidMissPunishMSKey;
extern NSString *SDInvalidRewardAdjustmentMSKey;
extern NSString *SDLeftRewardPCKey;
extern NSString *SDMatchRewardMSKey;
extern NSString *SDNontargetContrastPCKey;
extern NSString *SDRedoIncompMatchKey;
extern NSString *SDRespSpotSizeDegKey;
extern NSString *SDRespTimeMSKey;
extern NSString *SDRespWindowWidthDegKey;
extern NSString *SDRewardInvalidCRMSKey;
extern NSString *SDRewardInvalidHitMSKey;
extern NSString *SDRewardValidCRMSKey;
extern NSString *SDRewardValidHitMSKey;
extern NSString *SDSaccadeTimeMSKey;
extern NSString *SDSpeakRewardKey;
extern NSString *SDStimRepsPerBlockKey;
extern NSString *SDTooFastMSKey;
extern NSString *SDTrialsToBonusKey;
extern NSString *SDValidDecoyTrialsKey;
extern NSString *SDValidFAPunishMSKey;
extern NSString *SDValidInstructTrialsKey;
extern NSString *SDValidMissPunishMSKey;
extern NSString *SDValidRewardAdjustmentMSKey;
//Temporary**
extern NSString *SDRewardValidMissMSKey;
extern NSString *SDRewardValidFAMSKey;
extern NSString *SDRewardInvalidMissMSKey;
extern NSString *SDRewardInvalidFAMSKey;


// Stimulus settings dialog

extern NSString *SDSampleMSKey;
extern NSString *SDTestMSKey;
extern NSString *SDInterstim1MSKey;
extern NSString *SDInterstim2MSKey;
extern NSString *SDStimJitterPCKey;
extern NSString *SDInterstim1JitterPCKey;
extern NSString *SDInterstim2JitterPCKey;
extern NSString *SDChangeScaleKey;
extern NSString *SDOrientationChangesKey;
extern NSString *SDMaxDirChangeDegKey;
extern NSString *SDMinDirChangeDegKey;
extern NSString *SDChangeArrayKey;

extern NSString *SDKdlPhiDegKey;
extern NSString *SDKdlThetaDegKey;
extern NSString *SDRadiusDegKey;
extern NSString *SDSeparationDegKey;
extern NSString *SDSpatialFreqCPDKey;
extern NSString *SDSpatialPhaseDegKey;
extern NSString *SDTemporalFreqHzKey;

extern NSString *SDChangeKey;
extern NSString *SDInvalidChangeDegKey;
extern NSString *SDInvalidPCKey;
extern NSString *SDValidRewardKey;
extern NSString *SDValidRepsKey;
extern NSString *SDInvalidRepsKey;

extern NSString *SDTargetSpotAlphaKey;

extern long		argRand;

#import "SDStimuli.h"
@class SDDigitalOut;

extern long                     attendLoc;
extern BlockStatus             blockStatus;
extern BehaviorSetting         behaviorSetting;
extern BOOL                    brokeDuringStim;
extern SDDigitalOut            *digitalOut;
extern short                   keyCode;
extern BOOL                    resetFlag;
extern LLScheduleController    *scheduler;
extern SDStimuli               *stimuli;
extern long                    trialCounter;

#endif

extern LLTaskPlugIn            *task;


