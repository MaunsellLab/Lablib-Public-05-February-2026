/*
 *  MTF.h
 *  MTFeature
 *
 *  Copyright (c) 2006. All rights reserved.
 *
 */

//#define kRadiansPerDeg      (kPI / 180.0)
//#define kDegPerRadian		(180.0 / kPI)

// The following should be changed to be unique for each application

enum {kExpAttend = 0, kExpNormalize, kExpTypes};
enum {kPreferredDir = 0, kNullDir, kDirections};
enum {kPreferredStim = 0, kNullStim, kAttendedStim, kStimNum};
enum {kBlankStim = 0, kValidStim, kTargetStim, kFrontPadding, kBackPadding};
enum {kEOTFalseAlarm = kEOTIgnored + 1, kMyEOTTypes};
enum {kPlexonTrialStart = 1, kPlexonFixate, kPlexonStimulusOn, kPlexonStimulusOff, kPlexonTargetOn, kPlexonSaccade, kPlexonTrialEnd};

#define		kEOTForceQuit		kEOTQuit + 2
#define		kMaxContrasts			16
#define		kOutsideRFLoc			2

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
	long instructsDone;				// number of instructions completed this loc
	long presentationsPerDir;		// number of stimulus presentations on each loc (contrasts * reps)
	long presentationsDoneThisDir;	// number presentations completed, current loc, current block
	long dirsPerBlock;				// number of locations (kDirections)
	long dirsDoneThisBlock;			// number of locations completed, current block
	long blockLimit;				// number of blocks before stopping
	long blocksDone;				// number of blocks completed
} BlockStatus;

typedef struct StimDesc {
	long	stimOnFrame;
	long	stimOffFrame;
	short	typePreferred;
	short	typeNull;
	short	typeAttended;
	short	contrastPreferredIndex;
	short	contrastNullIndex;
	float	contrastPreferredPC;
	float	contrastNullPC;
	float	directionPreferredDeg;
	float	directionNullDeg;
	float	directionAttendDeg;
	float	coherencePreferred;
	float	coherenceNull;
	float	coherenceAttend;
} StimDesc;

typedef struct TrialDesc {
	BOOL	catchTrial;
	BOOL	instructTrial;
	long	experimentType;
	long	numStim;
	long	targetIndex;
	long	directionIndex;				// Index of base attended direction
	float	directionDeg;				// Base attended direction
	float	directionChangeDeg;			// Target attended direction
	float	targetCoherencePC;			// Target attended direction
} TrialDesc;

#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *MTFAcquireMSKey;
extern NSString *MTFBlockLimitKey;
extern NSString *MTFBreakPunishMSKey;
extern NSString *MTFCohThresholdGuessPCKey;
extern NSString *MTFCueMSKey;
extern NSString *MTFDirThresholdGuessKey;
extern NSString *MTFFixateKey;
extern NSString *MTFFixGraceMSKey;
extern NSString *MTFFixWindowWidthDegKey;
extern NSString *MTFIntertrialMSKey;
extern NSString *MTFMaxCoherencePCKey;
extern NSString *MTFMaxDirChangeDegKey;
extern NSString *MTFMaxTargetMSKey;
extern NSString *MTFMeanTargetMSKey;
extern NSString *MTFMinCoherencePCKey;
extern NSString *MTFMinDirChangeDegKey;
extern NSString *MTFNontargetContrastPCKey;
extern NSString *MTFNumInstructTrialsKey;
extern NSString *MTFPrecueMSKey;
extern NSString *MTFRespSpotSizeDegKey;
extern NSString *MTFRespTimeMSKey;
extern NSString *MTFRespWindowWidthDegKey;
extern NSString *MTFRewardMSKey;
extern NSString *MTFSaccadeTimeMSKey;
extern NSString *MTFStimRepsPerDirKey;
extern NSString *MTFDoSoundsKey;
extern NSString *MTFTestJitterDownPCKey;
extern NSString *MTFTestJitterUpPCKey;
extern NSString *MTFTooFastMSKey;
extern NSString *MTFTriesKey;
extern NSString *MTFVarRewardOnKey;
extern NSString *MTFVarRewardMinMSKey;
extern NSString *MTFVarRewardMaxMSKey;
extern NSString *MTFVarRewardTCKey;
extern NSString *MTFVarRewardMeanKey;

// Stimulus settings dialog

extern NSString *MTFExpTypeKey;
extern NSString *MTFContrastFactorKey;
extern NSString *MTFContrastsKey;
extern NSString *MTFInterstimMSKey;
extern NSString *MTFInterstimJitterPCKey;
extern NSString *MTFMaxContrastKey;
extern NSString *MTFStimDurationMSKey;
extern NSString *MTFStimJitterPCKey;
extern NSString *MTFStimLeadMSKey;

extern NSString *MTFAzimuthDegKey;
extern NSString *MTFDirectionDegKey;
extern NSString *MTFElevationDegKey;
extern NSString *MTFSpatialPhaseDegKey;
extern NSString *MTFTemporalFreqHzKey;

@class MTFDigitalOut;
#import "MTFStimuli.h";

BlockStatus				blockStatus;
BOOL					brokeDuringStim;
MTFDigitalOut			*digitalOut;
long					directionIndex;
BOOL					resetFlag;
LLScheduleController	*scheduler;
long					stimDone[kMaxContrasts][kMaxContrasts];
MTFStimuli				*stimuli;
NSTimeInterval			tooFastExpire;
NSTimeInterval			tooFastExpireDist;
NSTimeInterval			respTimeWinDist;

#endif

LLTaskPlugIn			*task;
