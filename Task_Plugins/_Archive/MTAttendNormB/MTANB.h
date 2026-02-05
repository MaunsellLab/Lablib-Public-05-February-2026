/*
 *  MTANB.h
 *  MTAttendNormB
 *
 *  Copyright (c) 2009. All rights reserved.
 *
 */

#define kPI          		(atan(1) * 4)
#define k2PI         		(atan(1) * 4 * 2)
#define kRadiansPerDeg      (kPI / 180.0)
#define kDegPerRadian		(180.0 / kPI)

// The following should be changed to be unique for each application

enum {kAttInLoc0 = 0, kAttInLoc1, kAttOutPreferred, kAttOutNull, kAttOutInter, kNumStates};
enum {kPreferredDirection, kNullDirection, kInterDirection, kNumDir};
enum {kInGabor0 = 0, kInGabor1, kOutGabor, kNumStim};
enum {kNullStim = 0, kValidStim, kTargetStim, kFrontPadding, kBackPadding};
enum {kEOTEarly = kEOTTypes, kEOTDistractor, kExtendedEOTTypes};
enum {kPlexonTrialStart = 1, kPlexonFixate, kPlexonCueOn, kPlexonCueOff, kPlexonStimulusOn, kPlexonStimulusOff, 
			kPlexonTargetOn, kPlexonSaccade, kPlexonTrialEnd};

#define		kMaxContrasts			4

typedef struct {
	long trials;
	float threshold;
	float confidenceInterval;
} QuestResults;

typedef struct {
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value
	float   factor;				// factor between values
} StimParams;

typedef struct BlockStatus {
	long attendState;				// which attention condition is current
	long attendLoc;					// currently attended location;
	long instructsDone;				// number of instructions completed this loc
	long presDoneThisState;			// number presentations completed, current loc, current block
	long presPerState[kNumStates];	// number of stimulus presentations on each loc (contrasts * reps)
	long contrastsPerState[kNumStates]; // number of active contrasts in each state
	long statesPerBlock;			// number of locations (kNumStim)
	long statesDoneThisBlock;		// number of locations completed, current block
	long doneStates[kNumStates]; // which states have been done
	long blockLimit;				// number of blocks before stopping
	long blocksDone;				// number of blocks completed
} BlockStatus;

typedef struct StimDesc {
	long	attendState;			// one of 5 kNumStates
	long	attendLoc;				// one of 3 kNumStim locations, 0 & 1 in RF, 2 outside RF
	long	stimOnFrame;
	long	stimOffFrame;
	short	types[kNumStim];		// type of stimulus (null, valid, target, frontPad, backPad)
	long	dirTypes[kNumStim];		// direction assigned each stimulus location (P, N, or I)
	short	contrastIndices[kNumStim];	// index of contrast value at each location
	float	contrastsPC[kNumStim];		// % contrast value at each location
	float	directionsDeg[kNumStim];	// direction at each location
} StimDesc;

typedef struct TrialDesc {
	BOOL	catchTrial;
	BOOL	instructTrial;
	long	attendState;
	long	attendLoc;
	long	numStim;
	long	rewardMS;
	long	targetIndices[kNumStim]; // stim index in trial (count) for the target/distractor at each location
	long	dirTypes[kNumStim];		// direction being used (preferred, null and whatever's outside)
	float	targetDirectionChangesDeg[kNumStim];	// current target/distractor change by location
	float	directionsDeg[kNumDir];	// direction by Preferred, Null, Intermediate
} TrialDesc;

#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *MTANBAcquireMSKey;
extern NSString *MTANBBlockLimitKey;
extern NSString *MTANBBreakPunishMSKey;
extern NSString *MTANBCatchTrialPCKey;
extern NSString *MTANBCueMSKey;
extern NSString *MTANBDoVarRewardsKey;
extern NSString *MTANBFixateKey;
extern NSString *MTANBFixGraceMSKey;
extern NSString *MTANBFixWindowWidthDegKey;
extern NSString *MTANBIntertrialMSKey;
extern NSString *MTANBMaxTargetMSKey;
extern NSString *MTANBMeanTargetMSKey;
extern NSString *MTANBNontargetContrastPCKey;
extern NSString *MTANBNumInstructTrialsKey;
extern NSString *MTANBPrecueMSKey;
extern NSString *MTANBMeanDistractorMSKey;
extern NSString *MTANBRelDistContrastKey;
extern NSString *MTANBRespSpotSizeDegKey;
extern NSString *MTANBRespTimeMSKey;
extern NSString *MTANBRespWindowWidthDegKey;
extern NSString *MTANBRewardMSKey;
extern NSString *MTANBVarRewardMaxMSKey;
extern NSString *MTANBVarRewardMinMSKey;
extern NSString *MTANBSaccadeTimeMSKey;
extern NSString *MTANBStimRepsPerBlockKey;
extern NSString *MTANBSpeedDPSKey;
extern NSString *MTANBDoSoundsKey;
extern NSString *MTANBTooFastMSKey;
extern NSString *MTANBTrainingModeKey;
extern NSString *MTANBTriesKey;
extern NSString *MTANBVarRewardMeanKey;
extern NSString *MTANBVarRewardTCMSKey;

// Quest

extern NSString *MTANBQuestJitterPCKey;
extern NSString *MTANBQuestGuessDegKey;
extern NSString *MTANBQuest0CriterionKey;
extern NSString *MTANBQuest1CriterionKey;
extern NSString *MTANBQuest2CriterionKey;
extern NSString *MTANBQuest3CriterionKey;
extern NSString *MTANBQuest4CriterionKey;

// Stimulus settings dialog

extern NSString *MTANBContrastFactorKey;
extern NSString *MTANBContrastsKey;
extern NSString *MTANBInterstimMSKey;
extern NSString *MTANBInterstimJitterPCKey;
extern NSString *MTANBMaxContrastKey;
extern NSString *MTANBStimDurationMSKey;
extern NSString *MTANBStimJitterPCKey;
extern NSString *MTANBStimLeadMSKey;

extern NSString *MTANBEccentricityDegKey;
extern NSString *MTANBKdlPhiDegKey;
extern NSString *MTANBKdlThetaDegKey;
extern NSString *MTANBDirectionDegKey;
extern NSString *MTANBPolarAngleDegKey;
extern NSString *MTANBRadiusDegKey;
extern NSString *MTANBSeparationDegKey;
extern NSString *MTANBSigmaDegKey;
extern NSString *MTANBSpatialFreqCPDKey;
extern NSString *MTANBSpatialPhaseDegKey;

@class MTANBDigitalOut;
#import "MTANBStimuli.h"

BlockStatus				blockStatus;
BOOL					brokeDuringStim;
MTANBDigitalOut			*digitalOut;
BOOL					resetFlag;
LLNormDist              *rewardAverage;
LLScheduleController	*scheduler;
long					stimDone[kNumStates][kMaxContrasts][kMaxContrasts];
MTANBStimuli			*stimuli;

#endif

LLTaskPlugIn            *task;


