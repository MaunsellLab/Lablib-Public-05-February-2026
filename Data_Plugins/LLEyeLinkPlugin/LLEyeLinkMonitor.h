//
// LLEyeLinkMonitor.h
// Lablib
//
// Copyright 2003-2026 . All rights reserved.
//

#import <Lablib/LLMonitor.h>
#import "LLEyeLinkMonitorSettings.h"

#define kDoWarnDriftKey     @"LL EyeLink Do Warn Drift"
#define kDriftLimitKey      @"LL EyeLink Drift Limit"

typedef struct {
	double	cumulativeTimeMS;							// duration of sequence based on CPU clock
	long	samples;									// number of sample sets collected
    double	AIPeriodMS;								// period for one sample set
    long 	sequences;
} EyeLinkMonitorValues;

@interface  LLEyeLinkMonitor : NSObject <LLMonitor> {
}

- (void)doAlarm:(NSString *)message;
- (void)initValues:(EyeLinkMonitorValues *)pValues;
- (instancetype)initWithID:(NSString *)ID description:(NSString *)description;
- (void)resetCounters;
- (void)sequenceValues:(EyeLinkMonitorValues)current;
- (NSString *)valueString:(EyeLinkMonitorValues *)pValues;
- (NSString *)uniqueKey:(NSString *)commonKey;

@end

