//
// LLMCCDAQMonitor.h
// Lablib
//
// Copyright 2003-2026 . All rights reserved.
//

#import <Lablib/LLMonitor.h>
#import "LLMCCDAQMonitorSettings.h"

extern NSString	*doWarnDriftKey;
extern NSString	*driftLimitKey;

typedef struct {
	double	cumulativeTimeMS;							// duration of sequence based on CPU clock
	long	samples;									// number of sample sets collected
    double	AIPeriodMS;								// period for one sample set
    long 	sequences;
} LLMCCDAQMonitorValues;

@interface  LLMCCDAQMonitor : NSObject <LLMonitor> {
}

- (void)doAlarm:(NSString *)message;
- (void)initValues:(LLMCCDAQMonitorValues *)pValues;
- (instancetype)initWithID:(NSString *)ID description:(NSString *)description;
- (void)resetCounters;
- (void)sequenceValues:(LLMCCDAQMonitorValues)current;
- (NSString *)valueString:(LLMCCDAQMonitorValues *)pValues;
- (NSString *)uniqueKey:(NSString *)commonKey;

@end

