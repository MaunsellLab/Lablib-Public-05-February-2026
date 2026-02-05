//
// UtilityFunctions.m
//
// Copyright 2006-2024. All rights reserved.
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

//enum {kUseLeftEye = 0, kUseRightEye, kUseBothEyes};

@implementation MSUtilities

+ (void)postFileEvents;
{
    char *idString = "MemorySaccade Version 1.0";
    
    [self reset];
     [msTask.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [msTask.dataDoc putEvent:@"blockStatus" withData:msTask.pBS];
    [msTask.dataDoc putEvent:@"taskSetting" withData:(Ptr)[MSUtilities getTaskSetting]];
     }
     
+ (void)requestReset;
{
    if (msTask.mode == kTaskIdle) {
        [self reset];
    }
    else {
        msTask.resetFlag = YES;
    }
}

+ (void)reset;
{
    long resetType = 0;
    
    [msTask.dataDoc putEvent:@"reset" withData:&resetType];
    [msTask.digitalOut outputEventName:@"reset" withData:resetType];
}

//+ (float)spikeRateFromStimValue:(float)normalizedValue;
//{
//    double vSquared;
//    
//    vSquared = normalizedValue * normalizedValue;
//    return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
//}
//
+ (TaskSetting *)getTaskSetting;
{
    static TaskSetting taskSetting;
    
    taskSetting.intertrialMS =  [msTask.defaults integerForKey:kMSIntertrialMSKey];
    taskSetting.acquireMS =  [msTask.defaults integerForKey:kMSAcquireMSKey];
    taskSetting.fixateMS = [msTask.defaults integerForKey:kMSFixateMSKey];
    taskSetting.fixateJitterPC = [msTask.defaults integerForKey:kMSFixJitterPCKey];
    taskSetting.goalDurMS = [msTask.defaults integerForKey:kMSGoalMSKey];
    taskSetting.delayMS = [msTask.defaults integerForKey:kMSDelayMSKey];
    taskSetting.delayJitterPC = [msTask.defaults integerForKey:kMSDelayJitterPCKey];
    taskSetting.breakPunishMS = [msTask.defaults integerForKey:kMSErrorTimeoutMSKey];
    taskSetting.fixWinWidthDeg = [msTask.defaults floatForKey:kMSFixWindowWidthDegKey];
    taskSetting.respWinWidthDeg = [msTask.defaults floatForKey:kMSRespWindowWidthDegKey];
    taskSetting.postResponseMS = [msTask.defaults integerForKey:kMSPostResponseMSKey];
    return &taskSetting;
}

+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([msTask.defaults integerForKey:kMSEyeToUseKey]) {
        case kUseLeftEye:
        default:
            inWindow = [window inWindowDeg:(msTask.currentEyesDeg)[kLeftEye]];
            break;
        case kUseRightEye:
            inWindow = [window inWindowDeg:(msTask.currentEyesDeg)[kRightEye]];
            break;
        case kUseBothEyes:
            inWindow = [window inWindowDeg:(msTask.currentEyesDeg)[kLeftEye]] &&
            [window inWindowDeg:(msTask.currentEyesDeg)[kRightEye]];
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
    
    msTask.pBS->numPositions = [msTask.defaults integerForKey:kMSNumPositionsKey];
    msTask.pBS->repsPerPosition = [msTask.defaults integerForKey:kMSRepsPerPositionKey];
    msTask.pBS->visualRepsPerPosition = [msTask.defaults integerForKey:kMSVisualRepsPerPositionKey];
    msTask.pBS->blockLimit = [msTask.defaults integerForKey:kMSBlockLimitKey];
    
    position0Rad = [msTask.defaults doubleForKey:kMSPosition0DegKey] * 2*M_PI / 360;
    angleDiffRad = 2*M_PI / msTask.pBS->numPositions;
    eccenDeg = [msTask.defaults doubleForKey:kMSEccentricityDegKey];
    for (index = 0; index < msTask.pBS->numPositions; index++) {
        angleRad = position0Rad + index*angleDiffRad;
        angleDeg = angleRad * 360 / 2 / M_PI;
        msTask.pBS->azimuthDeg[index] = eccenDeg*cos(angleRad);
        msTask.pBS->elevationDeg[index] = eccenDeg*sin(angleRad);
        msTask.pBS->polarDeg[index] = angleDeg;
    }
}

@end
