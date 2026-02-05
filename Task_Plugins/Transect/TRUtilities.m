//
// TRUtilities.m
//
// Copyright 2017-2026 All rights reserved.
//

#import "TR.h"
#import "TRUtilities.h"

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

@implementation TRUtilities

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
{
    float oldValue = *pFloat;

    *pFloat = newValue;
    return (oldValue != *pFloat);
}

+ (BOOL)longValueChanged:(long)newValue oldValue:(long *)pLong;
{
    long oldValue = *pLong;

    *pLong = newValue;
    return (oldValue != *pLong);
}

// Version 1: Included version string, corrected error where voltages rather than powers were posted.
// Version 1.1: Added opto contrast setting to trialDesc
// Version 2.0: Fixed bug on RTs for in LLBehavMonitor

+ (void)postFileEvents;
{
    long lValue;
    float version = 2.0;
    char *idString = "Transect Version 2.0";
    
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"blockStatus" withData:&trBlockStatus];
    [task.dataDoc putEvent:@"version" withData:&version];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kLLSubjectNumberKey];
    [task.dataDoc putEvent:@"subjectNumber" withData:&lValue];
    lValue = task.dataController.usingSyntheticDevice;
    [task.dataDoc putEvent:@"syntheticData" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kTRBlockLimitKey];
    [task.dataDoc putEvent:@"blockLimit" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kTRPreStimMaxMSKey];
    [task.dataDoc putEvent:@"preStimMaxMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kTRPreStimMinMSKey];
    [task.dataDoc putEvent:@"preStimMinMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kTRIntertrialJitterPCKey];
    [task.dataDoc putEvent:@"intertrialMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kTRIntertrialJitterPCKey];
    [task.dataDoc putEvent:@"intertrialJitterPC" withData:&lValue];
    lValue =  task.behaveMonitor.acquireMS;
    [task.dataDoc putEvent:@"acquireMS" withData:&lValue];
    lValue = task.behaveMonitor.reactMS;
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kTRTooFastMSKey];
    [task.dataDoc putEvent:@"tooFastMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kTRErrorTimeoutMSKey];
    [task.dataDoc putEvent:@"errorTimeoutMS" withData:&lValue];
}

+ (void)requestReset;
{
    if (task.mode == kTaskIdle) {
        [self reset];
    }
    else {
        task.resetFlag = YES;
    }
}

+ (void)reset;
{
    long resetType = 0;
    
    task.resetFlag = NO;
    [task.dataDoc putEvent:@"reset" withData:&resetType];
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
    j = (int)iy / kNDIV;
    iy = iv[j];
    iv[j] = *idum;
    
    temp = kAM * iy;

    if (temp > kRNMX)
        return kRNMX;
    else
        return temp;
}

@end
