/*
 *  DCTUN.h
 *  DCTuning
 *
 *  Copyright (c) 2006. All rights reserved.
 *
 */

#define kPI          		(atan(1) * 4)
#define k2PI         		(atan(1) * 4 * 2)
#define kRadiansPerDeg      (kPI / 180.0)
#define kDegPerRadian		(180.0 / kPI)
#define kMaxNameChar		32
#define kMaxSteps			32

// The following should be changed to be unique for each application

enum {kLinearSpacing = 0, kLogSpacing, kSpacingType};
enum {kGabor = 0, kRandomDots, kStimTypes};

enum {kAuto = 0, kManual};

typedef struct {
	char	stimTypeName[kMaxNameChar];
	char	testTypeName[kMaxNameChar];
	long	stimTypeIndex;
	long	testTypeIndex;				// test type
	long	spacingType;				// linear or log spacing
	long	steps;						// number of active stimulus levels
	float   maxValue;					// maximum stimulus value
	float   minValue;					// maximum stimulus value
	float	values[kMaxSteps];			// list of stimulus values
} TestParams;

typedef struct BlockStatus {
	long blockLimit;					// number of blocks before stopping
	long blocksDone;					// number of blocks completed
	long stimDoneThisBlock;				// number of stim completed in this block
} BlockStatus;

typedef struct StimDesc {
	long	stimOnFrame;
	long	stimOffFrame;
	long	stimTypeIndex;
	long	stimIndex;
	float	eccentricityDeg;
	float	polarAngleDeg;
	float	testValue;
} StimDesc;

typedef struct TrialDesc {
	long	stimPerTrial;
} TrialDesc;

#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *DCTUNAcquireMSKey;
extern NSString *DCTUNBlockLimitKey;
extern NSString *DCTUNBreakPunishMSKey;
extern NSString *DCTUNFixateKey;
extern NSString *DCTUNFixGraceMSKey;
extern NSString *DCTUNFixWindowWidthDegKey;
extern NSString *DCTUNIntertrialMSKey;
extern NSString *DCTUNNumInstructTrialsKey;
extern NSString *DCTUNPreStimMSKey;
extern NSString *DCTUNRespTimeMSKey;
extern NSString *DCTUNRewardMSKey;
extern NSString *DCTUNStimPerTrialKey;
extern NSString *DCTUNDoSoundsKey;
extern NSString *DCTUNTooFastMSKey;

// Stimulus settings dialog

extern NSString *DCTUNInterstimMSKey;
extern NSString *DCTUNInterstimJitterPCKey;
extern NSString *DCTUNMaxValueKey;
extern NSString *DCTUNStimDurationMSKey;
extern NSString *DCTUNStimJitterPCKey;
extern NSString *DCTUNPreStimMSKey;

extern NSString *DCTUNCircularKey;
extern NSString *DCTUNStimNameKey;
extern NSString *DCTUNStimValuesKey;
extern NSString *DCTUNTestValuesKey;
extern NSString *DCTUNTestNameKey;
extern NSString *DCTUNTestSpacingTypeKey;
extern NSString *DCTUNTestStepsKey;
extern NSString *DCTUNMaxValueKey;
extern NSString *DCTUNMinValueKey;

extern NSString *DCTUNContrastPCKey;
extern NSString *DCTUNEccentricityDegKey;
extern NSString *DCTUNKdlPhiDegKey;
extern NSString *DCTUNKdlThetaDegKey;
extern NSString *DCTUNDirectionDegKey;
extern NSString *DCTUNPolarAngleDegKey;
extern NSString *DCTUNRadiusDegKey;
extern NSString *DCTUNSigmaDegKey;
extern NSString *DCTUNSpatialFreqCPDKey;
extern NSString *DCTUNSpatialPhaseDegKey;
extern NSString *DCTUNStimTypeIndexKey;
extern NSString *DCTUNSpeedDPSKey;
extern NSString *DCTUNTemporalFreqHzKey;

#import "DCTUNStimuli.h"
@class DCTUNDigitalOut;

BlockStatus						blockStatus;
DCTUNDigitalOut					*digitalOut;
BOOL							resetFlag;
LLScheduleController			*scheduler;
long							stimDone[kMaxSteps];
TestParams						testParams;
DCTUNStimuli					*stimuli;

#endif

LLTaskPlugIn					*task;


