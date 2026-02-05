/*
 *  MS.h
 *  MemorySaccade
 *
 *  Copyright (c) 2006-2020 All rights reserved.
 *
 */

#import <AppKit/AppKit.h>
#import <Lablib/Lablib.h>

#define kPI          		(atan(1) * 4)
#define k2PI         		(atan(1) * 4 * 2)
#define kRadiansPerDeg      (kPI / 180.0)
#define kDegPerRadian		(180.0 / kPI)
#define kMaxPositions       12

// The following should be changed to be unique for each application

enum Outcomes {kHit = 0, kFA, kMiss, kCR, kOutcomes};
enum {kMisdirected = 0, kEarly, kTooFast, kMissedCR, kBreak, kIncompleteTypes};
enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kLeftArrowKey = 123, kRightArrowKey, kDownArrowKey, kUpArrowKey};
enum {kRewardFixed = 0, kRewardVariable};
enum {  kTrialStartDigitOutCode =    0x0110,
        kFixOnDigitOutCode =         0x0120,
        kFixateDigitOutCode =        0x0130,
        kGoalOnDigitOutCode =        0x0140,
        kGoalOffDigitOutCode =       0x0150,
        kFixOffDigitOutCode =        0x0160,
        kSaccadeDigitOutCode =       0x0170,
        kTrialEndDigitOutCode =      0x0180,
        kReactDigitOutCode =         0x0190,
        kJuiceOnDigitOutCode =       0x0200,
        kMemorySaccadeDigitOutCode = 0x0300
        };

enum {kROTHit = 0, kROTFA, kROTMiss, kROTCR, kROTMisdirected, kROTMissedCR, kROTBreak, kROTIgnore, kROTQuit,
                    kROTUnknown, kROTTypes}; // custom EOT

static float rotColorValues[][kGuns] = {
    {0.0, 0.7, 0.0},		// green,   Hit
    {0.9, 0.0, 0.0},		// red,     FA
    {0.6, 0.4, 0.2},		// brown,   Miss
    {0.0, 0.7, 0.7},		// cyan,    CR
    {1.0, 0.5, 0.0},		// orange,  Misdirected
    {0.8, 0.7, 0.6},        // tan,     MissedCR
    {0.0, 0.0, 1.0},		// blue,    Break
    {0.5, 0.5, 0.5},		// gray,    Ignore
    {0.7, 0.0, 0.7},		// purple,  Quit
    {0.0, 0.0, 0.0},		// black,   Unknown
};


typedef struct {
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value (i.e., direction change in degree)
	float   minValue;			// minimum stimulus value
} StimParams;

typedef struct BlockStatus {
    long    numPositions;
    float   polarDeg[kMaxPositions];
    float   azimuthDeg[kMaxPositions];
    float   elevationDeg[kMaxPositions];
    long    repsPerPosition;
    long    visualRepsPerPosition;
    long    repsRemaining[kMaxPositions];
    long    visualRepsRemaining[kMaxPositions];
    long    repsDone;
    long	blocksDone;				// number of blocks completed
    long	blockLimit;				// number of blocks before stopping
} BlockStatus;

typedef struct TrialDesc {
    long        positionIndex;
    float       polarDeg;
    float       azimuthDeg;
    float       elevationDeg;
    long        fixateMS;
    long        goalDurMS;
    long        delayMS;
    long        tooFastMS;
    long        maxSaccadeDurMS;
    long        reactMS;
    long        rewardMS;
    BOOL        redoingError;
    BOOL        redoingIncomplete;
    BOOL        visuallyGuided;
    float       delayAlpha;
} TrialDesc;

typedef struct StimDesc {
    float	stimFrames;
    float   delayAlpha;
    float   azimuthDeg;
    float   elevationDeg;
    float   outerRadiusDeg;
    float   innerRadiusDeg;
    long    shape;
} StimDesc;

typedef struct TaskSetting {
    long	intertrialMS;
    long	acquireMS;
    long	fixateMS;
    long	fixateJitterPC;
    long    goalDurMS;
    long    delayMS;
    long    delayJitterPC;
    long	breakPunishMS;
    float	fixWinWidthDeg;
    float	respWinWidthDeg;
} TaskSetting;

#ifndef	NoGlobals

#define kMSPosition0DegKey          @"MSPosition0Deg"
#define kMSNumPositionsKey          @"MSNumPositions"
#define kMSRepsPerPositionKey       @"MSRepsPerPosition"
#define kMSVisualRepsPerPositionKey @"MSVisualRepsPerPosition"
#define kMSEccentricityDegKey       @"MSEccentricityDeg"

// Task settings dialog
extern NSString *MSAcquireMSKey;
extern NSString *MSBlockLimitKey;
extern NSString *MSBreakPunishMSKey;
extern NSString *MSDelayJitterPCKey;
extern NSString *MSDelayMSKey;
extern NSString *MSDelayAlphaKey;
extern NSString *MSDoSoundsKey;
extern NSString *MSEyeToUseKey;
extern NSString *MSFixateKey;
extern NSString *MSFixateMSKey;
extern NSString *MSFixJitterPCKey;
extern NSString *MSFixWindowWidthDegKey;
extern NSString *MSGoalMSKey;
extern NSString *MSIntertrialMSKey;
extern NSString *MSRedoErrorKey;
extern NSString *MSRedoIncompleteKey;
extern NSString *MSRespTimeMSKey;
extern NSString *MSRespWindowWidthDegKey;
extern NSString *MSRewardMSKey;
extern NSString *MSSaccadeTimeMSKey;
extern NSString *MSSubjectNumberKey;
extern NSString *MSTooFastMSKey;
extern NSString *MSTrialsToBonusKey;
extern NSString *MSVisuallyGuidedFractKey;

#import "MSStimuli.h"
@class MSDigitalOut;
#import "MemorySaccade.h"

extern MemorySaccade           *task;

extern BlockStatus             blockStatus;
extern TaskSetting             taskSetting;
extern MSDigitalOut            *digitalOut;
extern short                   keyCode;
extern BOOL                    resetFlag;
extern LLScheduleController    *scheduler;
extern long                    trialCounter;

#endif

