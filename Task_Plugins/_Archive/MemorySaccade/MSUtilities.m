//
//  UtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MS.h"
#import "MSUtilities.h"

#define kC50Squared            0.09
#define kDrivenRate            100.0
#define kSpontRate            5.0

// used in randUnitInterval()
#define kIA                    16807
#define kIM                    2147483647
#define kAM                    (1.0 / kIM)
#define kIQ                    127773
#define kIR                    2836
#define kNTAB                32
#define kNDIV                (1 + (kIM - 1) / kNTAB)
#define kEPS                1.2e-7
#define kRNMX                (1.0 - kEPS)

enum {kUseLeftEye = 0, kUseRightEye, kUseBinocular};

@implementation MSUtilities

+ (void)postFileEvents;
{
//    long lValue;
    char *idString = "MemorySaccade Version 1.0";
    
    [self reset];
     [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    [task.dataDoc putEvent:@"taskSetting" withData:(Ptr)[MSUtilities getTaskSetting]];
//    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:MSSubjectNumberKey];
//    [task.dataDoc putEvent:@"subjectNumber" withData:&lValue];
    
    //lValue = [[NSUserDefaults standardUserDefaults] integerForKey:MSBlockLimitKey];
    //[[[task dataDoc] putEvent:@"blockLimit" withData:&lValue];
    //lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:MSIntertrialJitterPCKey];
    //[[task dataDoc] putEvent:@"intertrialMS" withData:&lValue];
    //lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:MSAcquireMSKey];
    //[[task dataDoc] putEvent:@"acquireMS" withData:&lValue];
    //lValue = [[NSUserDefaults standardUserDefaults] integerForKey:MSTooFastMSKey];
    //[[task dataDoc] putEvent:@"tooFast" withData:&lValue];
     }
     
+ (void)requestReset;
{
    if (task.mode == kTaskIdle) {
        [self reset];
    }
    else {
        resetFlag = YES;
    }
}

+ (void)reset;
{
    long resetType = 0;
    
    [task.dataDoc putEvent:@"reset" withData:&resetType];
}

+ (float)spikeRateFromStimValue:(float)normalizedValue;
{
    double vSquared;
    
    vSquared = normalizedValue * normalizedValue;
    return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}

+ (TaskSetting *)getTaskSetting;
{
    static TaskSetting taskSetting;
    
    taskSetting.intertrialMS =  [[NSUserDefaults standardUserDefaults] integerForKey:MSIntertrialMSKey];
    taskSetting.acquireMS =  [[NSUserDefaults standardUserDefaults] integerForKey:MSAcquireMSKey];
    taskSetting.fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:MSFixateMSKey];
    taskSetting.fixateJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:MSFixJitterPCKey];
    taskSetting.goalDurMS = [[NSUserDefaults standardUserDefaults] integerForKey:MSGoalMSKey];
    taskSetting.delayMS = [[NSUserDefaults standardUserDefaults] integerForKey:MSDelayMSKey];
    taskSetting.delayJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:MSDelayJitterPCKey];
    taskSetting.breakPunishMS = [[NSUserDefaults standardUserDefaults] integerForKey:MSBreakPunishMSKey];
    taskSetting.fixWinWidthDeg = [[NSUserDefaults standardUserDefaults] floatForKey:MSFixWindowWidthDegKey];
    taskSetting.respWinWidthDeg = [[NSUserDefaults standardUserDefaults] floatForKey:MSRespWindowWidthDegKey];
    
    return &taskSetting;
}

+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:MSEyeToUseKey]) {
        case kUseLeftEye:
        default:
            inWindow = [window inWindowDeg:(task.currentEyesDeg)[kLeftEye]];
            break;
        case kUseRightEye:
            inWindow = [window inWindowDeg:(task.currentEyesDeg)[kRightEye]];
            break;
        case kUseBinocular:
            inWindow = [window inWindowDeg:(task.currentEyesDeg)[kLeftEye]] &&
            [window inWindowDeg:(task.currentEyesDeg)[kRightEye]];
            break;
    }
    return inWindow;
}

+ (float)randUnitInterval:(long *)idum;
{
    int j;
    long k;
    static long iy = 0;
    static long iv[kNTAB];
    float temp;    
    
    if (*idum <= 0 || !iy) {
        if (-(*idum) < 1)
            *idum = 1;
        else *idum = -(*idum);
        
        for (j = kNTAB + 7; j >= 0; j--) {
            k = (*idum) / kIQ;
            *idum = kIA * (*idum - k * kIQ) - kIR * k;
            if (*idum < 0)
                *idum += kIM;
            if (j < kNTAB)
                iv[j] = *idum;        
        }
        iy = iv[0];    
    }
    k = (*idum) / kIQ;
    *idum = kIA * (*idum - k * kIQ) - kIR *k;
    
    if (*idum < 0)
        *idum += kIM;    
    j = (int)(iy / kNDIV);
    iy = iv[j];
    iv[j] = *idum;
    
    temp = kAM * iy;

    if (temp > kRNMX)
        return kRNMX;
    else
        return temp;
}
    

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into a structure.

+ (void)updateBlockStatus;
{
    double position0Rad, angleRad, angleDiffRad, eccenDeg, angleDeg;
    long index;
    
    blockStatus.numPositions = [[NSUserDefaults standardUserDefaults] integerForKey:kMSNumPositionsKey];
    blockStatus.repsPerPosition = [[NSUserDefaults standardUserDefaults] integerForKey:kMSRepsPerPositionKey];
    blockStatus.visualRepsPerPosition =
                            [[NSUserDefaults standardUserDefaults] integerForKey:kMSVisualRepsPerPositionKey];
    blockStatus.blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:MSBlockLimitKey];
    
    position0Rad = [[NSUserDefaults standardUserDefaults] doubleForKey:kMSPosition0DegKey] * 2*M_PI / 360;
    angleDiffRad = 2*M_PI / blockStatus.numPositions;
    eccenDeg = [[NSUserDefaults standardUserDefaults] doubleForKey:kMSEccentricityDegKey];
    for (index = 0; index < blockStatus.numPositions; index++) {
        angleRad = position0Rad + index*angleDiffRad;
        angleDeg = angleRad * 360 / 2 / M_PI;
        blockStatus.azimuthDeg[index] = eccenDeg*cos(angleRad);
        blockStatus.elevationDeg[index] = eccenDeg*sin(angleRad);
        blockStatus.polarDeg[index] = angleDeg;
    }
}

@end
