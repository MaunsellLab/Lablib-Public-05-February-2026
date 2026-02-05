/*
 *  SDR.h
 *  SignalDetection3
 *
 * Support plugin created for Supriya Ghose to allow control of d' using effort.  It is closely modeled on 
 * SignalDetection2, and uses the same keywords as SignalDetection2. It differs primarily in the way that
 * sample and test orientations are selected.
 *
 *  Copyright (c) 2015. All rights reserved.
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

#define	kMaxOriChanges			12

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

// The indices and oriDeg in TrialSide are all based on sample orientation being equal to 0¡.  Only the StimDescs
// created in SDRStimuli have the final orientations, which are offset by the base orientations of the Gabors.

typedef struct TrialSide {                          // description of the sample, test 1 and test 2 on one side
    long    oriIndices[kStimTypes];                 // kSampleStim 0:base 1:+90¡; kTest?Stim: index BS.orientationsDeg
    float   oriDegs[kStimTypes];                    // deg of the orientations
    float   oriChangeDeg;                           // change between sample and target orientations
} TrialSide;

typedef struct TrialDesc {                          // description of one trial
    BOOL        instructTrial;                      // flag for instruction trial
    BOOL        validTrial;                         // flag for valid trial
    BOOL        decoyTrial;                         // flag for decoy trial
    BOOL        matchTrial;                         // flag for match trial
    BOOL        toBeRedone;                         // flag to repeat exact same trial
    long        rewardMS;                           // reward for this trial
    long        attendLoc;                          // attended (valid) location
    long        correctLoc;                         // correct location (same as attendLoc on valid trials)
    TrialSide   trialSide[kLocations];              // description of stimuli on each side
} TrialDesc;

typedef struct BlockStatus {
    long	numOri;                                 // num valid ori changes active
    float	orientationsDeg[kMaxOriChanges];        // list of the valid ori changes, 0 is match, 1-numOri+1 the changes
    long    validReps[kMaxOriChanges];              // num reps of each valid ori change
    long    invalidReps[kMaxOriChanges];            // num reps of each invalid ori change
    long    repsDone;                               // num trials done in this block
    long    repsPerSide;                            // num trials to be done in each block
    long	validRepsRemaining[2][kMaxOriChanges];  // num valid trials remaining; 2 for base ori/orthog ori
    long    invalidRepsRemaining[2][kMaxOriChanges];// num invalid trials remaining; 2 for base ori/orthog ori
    long    validInstructTrials;                    // num instruction and decoy trials to do and which have been done
    long    invalidInstructTrials;                  // .
    long    validInstructDone;                      // .
    long    invalidInstructDone;                    // .
    long    validDecoyTrials;
    long    invalidDecoyTrials;
    long    validDecoyDone;
    long    invalidDecoyDone;
	long	sidesDone;                              // number of sides (out of kLocations) done
	long	blockLimit;                             // number of blocks before stopping
	long	blocksDone;                             // number of blocks completed
//    float   invalidChangeDeg;                       // size of the invalid change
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

extern NSString *SDRAcquireMSKey;
extern NSString *SDRBlockLimitKey;
extern NSString *SDRBreakPunishMSKey;
extern NSString *SDRCountFAKay;
extern NSString *SDRCueMSKey;
extern NSString *SDRChageScaleKey;
extern NSString *SDRDoSoundsKey;
extern NSString *SDREyeToUseKey;
extern NSString *SDRFixateKey;
extern NSString *SDRFixateMSKey;
extern NSString *SDRFixGraceMSKey;
extern NSString *SDRFixJitterPCKey;
extern NSString *SDRFixWindowWidthDegKey;
extern NSString *SDRIntertrialMSKey;
extern NSString *SDRIntertrialJitterPCKey;
extern NSString *SDRInvalidDecoyTrialsKey;
extern NSString *SDRInvalidFAPunishMSKey;
extern NSString *SDRInvalidInstructTrialsKey;
extern NSString *SDRInvalidMissPunishMSKey;
extern NSString *SDRInvalidRewardAdjustmentMSKey;
extern NSString *SDRLeftRewardPCKey;
extern NSString *SDRMatchRewardMSKey;
extern NSString *SDRNontargetContrastPCKey;
//extern NSString *SDRRedoIncompMatchKey;

extern NSString *SDRRedoIncompValidMatchKey;
extern NSString *SDRRedoIncompInvalidMatchKey;
extern NSString *SDRRedoIncompValidNonmatchKey;
extern NSString *SDRRedoIncompInvalidNonmatchKey;

extern NSString *SDRRespSpotSizeDegKey;
extern NSString *SDRRespTimeMSKey;
extern NSString *SDRRespWindowWidthDegKey;
extern NSString *SDRRewardInvalidCRMSKey;
extern NSString *SDRRewardInvalidHitMSKey;
extern NSString *SDRRewardValidCRMSKey;
extern NSString *SDRRewardValidHitMSKey;
extern NSString *SDRSaccadeTimeMSKey;
extern NSString *SDRSpeakRewardKey;
extern NSString *SDRStimRepsPerBlockKey;
extern NSString *SDRTooFastMSKey;
extern NSString *SDRTrialsToBonusKey;
extern NSString *SDRValidDecoyTrialsKey;
extern NSString *SDRValidFAPunishMSKey;
extern NSString *SDRValidInstructTrialsKey;
extern NSString *SDRValidMissPunishMSKey;
extern NSString *SDRValidRewardAdjustmentMSKey;
//Temporary**
extern NSString *SDRRewardValidMissMSKey;
extern NSString *SDRRewardValidFAMSKey;
extern NSString *SDRRewardInvalidMissMSKey;
extern NSString *SDRRewardInvalidFAMSKey;
extern NSString *SDRDoSideKey;
extern NSString *SDRDoRWLossSoundsKey;


// Stimulus settings dialog

extern NSString *SDRSampleMSKey;
extern NSString *SDRTestMSKey;
extern NSString *SDRInterstim1MSKey;
extern NSString *SDRInterstim2MSKey;
extern NSString *SDRStimJitterPCKey;
extern NSString *SDRInterstim1JitterPCKey;
extern NSString *SDRInterstim2JitterPCKey;
extern NSString *SDRChangeScaleKey;
extern NSString *SDROrientationChangesKey;
extern NSString *SDRMaxDirChangeDegKey;
extern NSString *SDRMinDirChangeDegKey;
extern NSString *SDRChangeArrayKey;

extern NSString *SDRKdlPhiDegKey;
extern NSString *SDRKdlThetaDegKey;
extern NSString *SDRRadiusDegKey;
extern NSString *SDRSeparationDegKey;
extern NSString *SDRSpatialFreqCPDKey;
extern NSString *SDRSpatialPhaseDegKey;
extern NSString *SDRTemporalFreqHzKey;

extern NSString *SDRChangeKey;
extern NSString *SDRInvalidPCKey;
extern NSString *SDRInvalidRepsKey;
extern NSString *SDRValidRepsKey;
extern NSString *SDRValidRewardKey;

extern NSString *SDRTargetSpotAlphaKey;

extern long		argRand;

#import "SDRStimuli.h"
@class SDRDigitalOut;

extern long                     attendLoc;
extern BlockStatus              blockStatus;
extern BehaviorSetting          behaviorSetting;
extern BOOL                     brokeDuringStim;
extern SDRDigitalOut            *digitalOut;
extern short                    keyCode;
extern BOOL                     resetFlag;
extern LLScheduleController     *scheduler;
extern SDRStimuli               *stimuli;
extern long                     trialCounter;

#endif

extern LLTaskPlugIn            *task;


