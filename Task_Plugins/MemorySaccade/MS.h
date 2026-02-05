/*
 *  MS.h
 *  MemorySaccade
 *
 *  Copyright 2006-2024. All rights reserved.
 *
 */
#import <Lablib/Lablib.h>

#ifdef MAIN
#define EXTERN
#else
#define EXTERN	extern 
#endif

#define kMaxPositions       12
#define kPI          		(atan(1) * 4)
#define k2PI         		(atan(1) * 4 * 2)
#define kRadiansPerDeg      (kPI / 180.0)
#define kDegPerRadian		(180.0 / kPI)

// The following should be changed to be unique for each application
enum Outcomes {kHit = 0, kFA, kMiss, kCR, kOutcomes};
enum {kMisdirected = 0, kEarly, kTooFast, kMissedCR, kBreak, kIncompleteTypes};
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
    BOOL        goalRemains;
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
    long    postResponseMS;
    long	breakPunishMS;
    float	fixWinWidthDeg;
    float	respWinWidthDeg;
} TaskSetting;

#ifndef	NoGlobals

// Task settings dialog
#define kMSAcquireMSKey                 @"MSAcquireMS"
#define kMSBlockLimitKey                @"MSBlockLimit"
#define kMSConsecRewardsKey             @"MSConsecRewards"
#define kMSDelayJitterPCKey             @"MSDelayJitterPC"
#define kMSDelayMSKey                   @"MSDelayMS"
#define kMSDelayAlphaKey                @"MSDelayAlpha"
#define kMSDoFreeRunKey                 @"MSDoFreeRun"
#define kMSEccentricityDegKey           @"MSEccentricityDeg"
#define kMSErrorTimeoutMSKey            @"MSErrorTimeoutMS"
#define kMSEyeToUseKey                  @"MSEyeToUse"
#define kMSFixateMSKey                  @"MSFixateMS"
#define kMSFixJitterPCKey               @"MSFixJitterPC"
#define kMSFixWindowWidthDegKey         @"MSFixWindowWidthDeg"
#define kMSGoalMSKey                    @"MSGoalMS"
#define kMSGoalRemainsKey               @"MSGoalRemains"
#define kMSIntertrialMSKey              @"MSIntertrialMS"
#define kMSNumPositionsKey              @"MSNumPositions"
#define kMSPlaySoundsKey                @"MSPlaySounds"
#define kMSPosition0DegKey              @"MSPosition0Deg"
#define kMSPostResponseMSKey            @"MSPostResponseMS"
#define kMSRedoErrorKey                 @"MSRedoError"
#define kMSRedoIncompleteKey            @"MSRedoIncomplete"
#define kMSRepsPerPositionKey           @"MSRepsPerPosition"
#define kMSReactMSKey                   @"MSReactMS"
#define kMSRespWindowWidthDegKey        @"MSRespWindowWidthDeg"
#define kMSRewardBaseKey                @"MSRewardBase"
#define kMSSaccadeTimeMSKey             @"MSSaccadeTimeMS"
#define kMSTaskStatusKey                @"MSTaskStatus"
#define kMSTooFastMSKey                 @"MSTooFastMS"
#define kMSVisuallyGuidedFractKey       @"MSVisuallyGuidedFract"
#define kMSVisualRepsPerPositionKey     @"MSVisualRepsPerPosition"

#endif

#import "MemorySaccade.h"

extern short                    keyCode;
extern MemorySaccade *msTask;
