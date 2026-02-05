//
// LLNIDAQMonitor.h
// Lablib
//
// Copyright 2003-2025 . All rights reserved.
//

#import <Lablib/LLMonitor.h>
#import "LLNIDAQMonitorSettings.h"

extern NSString	*doWarnDriftKey;
extern NSString	*driftLimitKey;

typedef struct {
	double	cumulativeTimeMS;							// duration of sequence based on CPU clock
	long	samples;									// number of sample sets collected
    double	AIPeriodMS;								// period for one sample set
    long 	sequences;
} LLNIDAQMonitorValues;

@interface  LLNIDAQMonitor : NSObject <LLMonitor> {
}

- (void)doAlarm:(NSString *)message;
- (void)initValues:(LLNIDAQMonitorValues *)pValues;
- (instancetype)initWithID:(NSString *)ID description:(NSString *)description;
- (void)resetCounters;
- (void)sequenceValues:(LLNIDAQMonitorValues)current;
- (NSString *)valueString:(LLNIDAQMonitorValues *)pValues;
- (NSString *)uniqueKey:(NSString *)commonKey;

@end

