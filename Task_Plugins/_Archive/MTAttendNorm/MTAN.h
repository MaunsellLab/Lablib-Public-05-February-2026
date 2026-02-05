/*
 *  MTAN.h
 *  MTAttendNorm
 *
 *  Copyright (c) 2009. All rights reserved.
 *
 */

#define kPI          		(atan(1) * 4)
#define k2PI         		(atan(1) * 4 * 2)
#define kRadiansPerDeg      (kPI / 180.0)
#define kDegPerRadian		(180.0 / kPI)

// The following should be changed to be unique for each application

enum {kAttPreferred = 0, kAttNull, kAttOutPreferred, kAttOutNull, kAttOutInter, kAttendStates};
enum {kPreferredGabor = 0, kNullGabor, kOutsideGabor, kNumStim};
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
	long presPerState[kAttendStates];	// number of stimulus presentations on each loc (contrasts * reps)
	long contrastsPerState[kAttendStates]; // number of active contrasts in each state
	long statesPerBlock;			// number of locations (kNumStim)
	long statesDoneThisBlock;		// number of locations completed, current block
	long doneStates[kAttendStates]; // which states have been done
	long blockLimit;				// number of blocks before stopping
	long blocksDone;				// number of blocks completed
} BlockStatus;

typedef struct StimDesc {
	long	attendState;
	long	attendLoc;
	long	stimOnFrame;
	long	stimOffFrame;
	short	types[kNumStim];
	short	contrastIndices[kNumStim];
	float	contrastsPC[kNumStim];
	float	directionsDeg[kNumStim];
} StimDesc;

typedef struct TrialDesc {
	BOOL	catchTrial;
	BOOL	instructTrial;
	long	attendState;
	long	attendLoc;
	long	numStim;
	long	targetIndices[kAttendStates];
	float	targetDirectionChangesDeg[kAttendStates];
	float	targetDirectionsDeg[kAttendStates];
	float	directionsDeg[kAttendStates];
} TrialDesc;

#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *MTANAcquireMSKey;
extern NSString *MTANBlockLimitKey;
extern NSString *MTANBreakPunishMSKey;
extern NSString *MTANCueMSKey;
extern NSString *MTANDoVarRewardsKey;
extern NSString *MTANFixateKey;
extern NSString *MTANFixGraceMSKey;
extern NSString *MTANFixWindowWidthDegKey;
extern NSString *MTANIntertrialMSKey;
extern NSString *MTANMaxTargetMSKey;
extern NSString *MTANMeanTargetMSKey;
extern NSString *MTANNontargetContrastPCKey;
extern NSString *MTANNumInstructTrialsKey;
extern NSString *MTANPrecueMSKey;
extern NSString *MTANMeanDistractorMSKey;
extern NSString *MTANRespSpotSizeDegKey;
extern NSString *MTANRespTimeMSKey;
extern NSString *MTANRespWindowWidthDegKey;
extern NSString *MTANRewardMSKey;
extern NSString *MTANVarRewardTCMSKey;
extern NSString *MTANVarRewardMaxMSKey;
extern NSString *MTANVarRewardMinMSKey;
extern NSString *MTANSaccadeTimeMSKey;
extern NSString *MTANStimRepsPerBlockKey;
extern NSString *MTANSpeedDPSKey;
extern NSString *MTANDoSoundsKey;
extern NSString *MTANTooFastMSKey;
extern NSString *MTANTriesKey;
extern NSString *MTANVarRewardMeanKey;

// Quest

extern NSString *MTANQuestJitterPCKey;
extern NSString *MTANQuestGuessDegKey;

// Stimulus settings dialog

extern NSString *MTANContrastFactorKey;
extern NSString *MTANContrastsKey;
extern NSString *MTANInterstimMSKey;
extern NSString *MTANInterstimJitterPCKey;
extern NSString *MTANMaxContrastKey;
extern NSString *MTANStimDurationMSKey;
extern NSString *MTANStimJitterPCKey;
extern NSString *MTANStimLeadMSKey;

extern NSString *MTANEccentricityDegKey;
extern NSString *MTANKdlPhiDegKey;
extern NSString *MTANKdlThetaDegKey;
extern NSString *MTANDirectionDegKey;
extern NSString *MTANPolarAngleDegKey;
extern NSString *MTANRadiusDegKey;
extern NSString *MTANSeparationDegKey;
extern NSString *MTANSigmaDegKey;
extern NSString *MTANSpatialFreqCPDKey;
extern NSString *MTANSpatialPhaseDegKey;

@class MTANDigitalOut;
#import "MTANStimuli.h"

BlockStatus				blockStatus;
BOOL					brokeDuringStim;
MTANDigitalOut			*digitalOut;
BOOL					resetFlag;
LLScheduleController	*scheduler;
long					stimDone[kAttendStates][kMaxContrasts][kMaxContrasts];
MTANStimuli				*stimuli;

#endif

LLTaskPlugIn					*task;


