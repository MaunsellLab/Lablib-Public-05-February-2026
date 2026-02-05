//
// LLITCMonitor.h
// Lablib
//
// Copyright 2003-2026 . All rights reserved.
//

#import "LLITC18_Defines.h"
#import "LLITCMonitorSettings.h"
#import <Lablib/LLMonitor.h>

extern NSString    *doWarnDriftKey;
extern NSString    *driftLimitKey;

typedef struct {
    short     ADMaxValues[kLLITC18ADChannels];
    short     ADMinValues[kLLITC18ADChannels];
    double    cumulativeTimeMS;                            // duration of sequence based on CPU clock
    long    samples;                                    // number of sample sets collected
    double    AIPeriodMS;                                // period for one sample set
    long    instructions;                                // number of sampling instructions completed
    double    instructionPeriodMS;                        // period for one instruction
    long     sequences;
    long    timestampCount[kLLITC18DigitalBits];
} ITCMonitorValues;

@interface  LLITCMonitor : NSObject <LLMonitor> {
}

- (void)doAlarm:(NSString *)message;
- (void)initValues:(ITCMonitorValues *)pValues;
- (instancetype)initWithID:(NSString *)ID description:(NSString *)description;
- (void)resetCounters;
- (void)sequenceValues:(ITCMonitorValues)current;
@property (readonly) BOOL success;
- (NSString *)valueString:(ITCMonitorValues *)pValues;
- (NSString *)uniqueKey:(NSString *)commonKey;

@end

