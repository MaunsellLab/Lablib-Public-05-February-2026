//
//  ARFUtilities.m
//  ARFMap
//
//  Created by John Maunsell on 7/2/12.
//  Copyright (c) 2012-2020 Harvard Medical School. All rights reserved.
//

#import "ARFUtilities.h"
#import "ARF.h"

NSString *ARFEyeToUseKey = @"ARFEyeToUse";

// used in randUnitInterval()
#define kIA					16807
#define kIM					2147483647
#define kAM					(1.0 / kIM)
#define kIQ					127773
#define kIR					2836
#define kNTAB				32
#define kNDIV				(1 + (kIM - 1) / kNTAB)
#define kEPS				1.2e-7
#define kRNMX				(1.0 - kEPS)

typedef enum {kUseLeftEye = 0, kUseRightEye, kUseBinocular} ARFEyeToUse;

@implementation ARFUtilities

+ (void)postFileEvents;
{
    //long lValue;
    //char *idString = "ARFMap Version 1.0";
    
    [self reset];
    //[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
    [[task dataDoc] putEvent:@"taskSetting" withData:(Ptr)[ARFUtilities getTaskSetting]];
    //lValue = [[NSUserDefaults standardUserDefaults] integerForKey:ARFSubjectNumberKey];
    //[[task dataDoc] putEvent:@"subjectNumber" withData:&lValue];
}

+ (void)requestReset;
{
    if ([task mode] == kTaskIdle) {
        [self reset];
    }
    else {
        resetFlag = YES;
    }
}

+ (void)reset;
{
    long resetType = 0;
    
    [[task dataDoc] putEvent:@"reset" withData:&resetType];
}

//+ (float)spikeRateFromStimValue:(float)normalizedValue;
//{
 //   double vSquared;
    
//    vSquared = normalizedValue * normalizedValue;
//    return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
//}

+ (TaskSetting *)getTaskSetting;
{
    static TaskSetting taskSetting;
    taskSetting.intertrialMS =  [[NSUserDefaults standardUserDefaults] integerForKey:ARFIntertrialMSKey];
    taskSetting.toneDurationMS =  [[NSUserDefaults standardUserDefaults] integerForKey:ARFToneDurationMSKey];
    taskSetting.acquireMS =  [[NSUserDefaults standardUserDefaults] integerForKey:ARFAcquireMSKey];
    taskSetting.fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:ARFFixateMSKey];
    taskSetting.fixateJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:ARFFixateJitterPCKey];
    taskSetting.fixWinWidthDeg = [[NSUserDefaults standardUserDefaults] floatForKey:ARFFixWindowWidthDegKey];
    
    return &taskSetting;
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


+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:ARFEyeToUseKey]) {
        case kUseLeftEye:
        default:
            inWindow = [window inWindowDeg:([task currentEyesDeg])[kLeftEye]];
            break;
        case kUseRightEye:
            inWindow = [window inWindowDeg:([task currentEyesDeg])[kRightEye]];
            break;
        case kUseBinocular:
            inWindow = [window inWindowDeg:([task currentEyesDeg])[kLeftEye]] && 
            [window inWindowDeg:([task currentEyesDeg])[kRightEye]];
            break;
    }
    return inWindow;
}

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into a structure.

+ (void)updateBlockStatus;
{
    //long index;
    
    blockStatus.noResps = [[NSUserDefaults standardUserDefaults] integerForKey:ARFNoRespsKey];
    blockStatus.blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:ARFBlockLimitKey];
}

@end
