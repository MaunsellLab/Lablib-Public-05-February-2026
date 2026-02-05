/*
 *  CP.h
 *  ChangeProbability
 *
 *  Copyright (c) 2012. All rights reserved.
 *
 */

#define		kMaxChanges			12

enum {kLinear = 0, kLogarithmic};
typedef enum {kLeftLoc = 0, kRightLoc, kStimLocs} StimLocations;
typedef enum {kCorrectLoc = 0, kWrongLoc, kRespLocs} RespLocations;
typedef enum {kLeftHigh = 0, kLeftLow, kRightHigh, kRightLow, kNumStates} TaskState;
typedef enum {kEOTWrongSide = kEOTTypes, kExtendedEOTTypes} MyEOTs;

// The *OffCodes must appear immeidately after the *OnCodes

typedef enum {kTrialStartCode = 1, kFixateCode, kCueOnCode, kCueOffCode, kSampleOnCode, kSampleOffCode, kTestOnCode,
            kTestOffCode, kTargetsOnCode, kTargetsOffCode, kSaccadeCode, kTrialEndCode} BlackRockCodes;

typedef struct RepStatus {
    long repsDone;
    long repsNeeded;
    long validRepsDone;
    long validRepsNeeded;
    long invalidRepsDone;
    long invalidRepsNeeded;
} RepStatus;

typedef struct BlockStatus {
	long blocksDone;				// number of blocks completed
	long blockLimit;				// number of blocks before stopping
	long statesPerBlock;			// number of states in each block
	long currentState;				// currently active state;
	long instructsDone;				// number of instructions completed for this state
    float changeProb;               // probability of an orientation change
	long numChanges;				// number of changes that are being tested
	float changes[kMaxChanges];
	float validReps[kMaxChanges];
	long validRepsDone[kMaxChanges];
	float invalidReps[kMaxChanges];
	long invalidRepsDone[kMaxChanges];
	long statesDoneThisBlock;		// number of states completed in the current block
	long doneStates[kNumStates];    // which states have been done
} BlockStatus;

typedef struct TrialDesc {
	BOOL	instructTrial;
	long	rewardMS;
    long    trialCount;
	long	currentState;
    long    relevantSide;               // 0 or 1
    float   relevantProb;               // 0 to 1
    float   changeProb;                 // 0 to 1.0, for both left and right
    long    probeSide;
    long    changeIndex;
    float   sideChangeDeg[kStimLocs];
    float   sampleOrientation[kStimLocs];
    float   testOrientation[kStimLocs];
} TrialDesc;

typedef struct StimDesc {               // Description of one presentation of stimuli at three locations
	long	attendState;                // TaskState
	long	attendLoc;                  // StimLoc: 0 in RF, 1 in or immediately outside, 2 far
    long    stimOnFrame;
	long	stimOffFrame;
	short	listTypes[kStimLocs];       // StimListType for each stimulus (null, valid, target, frontPad, backPad)
	long	stimTypes[kStimLocs];		// stimType assigned each stimulus location (P, N, or I)
	float	contrasts[kStimLocs];		// contrast value at each location
	float	directionsDeg[kStimLocs];	// direction at each location
	float	centerContrast[kStimLocs];	// contrast of center (which is the target
} StimDesc;

#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *CPAcquireMSKey;
extern NSString *CPBlockLimitKey;
extern NSString *CPBreakPunishMSKey;
extern NSString *CPChangeOriScaleKey;
extern NSString *CPChangeProbKey;
extern NSString *CPCueMSKey;
extern NSString *CPDelayTimeMSKey;
extern NSString *CPDoSoundsKey;
extern NSString *CPEyeFilterKey;
extern NSString *CPDoVarRewardsKey;
extern NSString *CPFixateKey;
extern NSString *CPFixGraceMSKey;
extern NSString *CPFixWindowWidthDegKey;
extern NSString *CPIntertrialMSKey;
extern NSString *CPMaxOriChangeDegKey;
extern NSString *CPMinOriChangeDegKey;
extern NSString *CPNumInstructTrialsKey;
extern NSString *CPOriChangeArrayKey;
extern NSString *CPOriChangesKey;
extern NSString *CPPostTestTimeMSKey;
extern NSString *CPPrecueMSKey;
extern NSString *CPPreSampleMSKey;
extern NSString *CPRespTimeMSKey;
extern NSString *CPRespWindowWidthDegKey;
extern NSString *CPRewardMSKey;
extern NSString *CPSaccadeTimeMSKey;
extern NSString *CPSampleTimeMSKey;
extern NSString *CPStartContrastPCKey;
extern NSString *CPStepDownPCKey;
extern NSString *CPTestTimeMSKey;
extern NSString *CPTooFastMSKey;
extern NSString *CPVarRewardTCMSKey;
extern NSString *CPVarRewardMaxMSKey;
extern NSString *CPVarRewardMinMSKey;

// Stimulus settings dialog

extern NSString *CPKdlPhiDegKey;
extern NSString *CPKdlThetaDegKey;
extern NSString *CPSpatialPhaseDegKey;

// Stimulus change array columns

extern NSString *CPChangeKey;
extern NSString *CPValidRepsKey;
extern NSString *CPInvalidRepsKey;

@class CPDigitalOut;
#import "CPStimuli.h"

BlockStatus             blockStatus;
CPDigitalOut            *digitalOut;
short                   keyboardDetect;
BOOL                    resetFlag;
LLNormDist              *rewardAverage;
LLScheduleController    *scheduler;
CPStimuli               *stimuli;

#endif

NSColor                 *stateColors[kNumStates];
LLTaskPlugIn            *task;

