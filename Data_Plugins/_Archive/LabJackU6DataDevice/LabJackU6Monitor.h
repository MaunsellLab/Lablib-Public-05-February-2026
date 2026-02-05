//
// LabJackU6Monitor.h
// Lablib
//
// Copyright 2016-2025. All rights reserved.
//

#import "LabJackU6MonitorSettings.h"
#import <Lablib/LLMonitor.h>

extern NSString	*doWarnDriftKey;
extern NSString	*driftLimitKey;

typedef struct {
	double	cumulativeTimeMS;							// duration of sequence based on CPU clock
	long	samples;									// number of sample sets collected
    double	AIPeriodMS;								// period for one sample set
    long 	sequences;
} LabJackU6MonitorValues;

@interface  LabJackU6Monitor : NSObject <LLMonitor> {
}

- (void)doAlarm:(NSString *)message;
- (void)initValues:(LabJackU6MonitorValues *)pValues;
- (instancetype)initWithID:(NSString *)ID description:(NSString *)description;
- (void)resetCounters;
- (void)sequenceValues:(LabJackU6MonitorValues)current;
- (NSString *)valueString:(LabJackU6MonitorValues *)pValues;
- (NSString *)uniqueKey:(NSString *)commonKey;

@end

