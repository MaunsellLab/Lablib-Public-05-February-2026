//
// LLScheduleController.h
//
// Copyright 2002-2025. All rights reserved.
//


#import <AppKit/AppKit.h>
#define    kStatUpdatePeriodS        1.0

@interface LLScheduleController : NSObject {

    double             n;
    double            maxValue;
    double            minValue;
    NSMutableArray     *scheduleArray;
    NSLock            *scheduleArrayLock;
    NSLock            *statLock;
    double             sum;
    double             sumsq;
}

@property (readonly, copy) NSString *report;

- (BOOL)abort:(id)schedule;
- (BOOL)isActive:(id)schedule;
- (id)schedule:(SEL)selector toTarget:(id)target;
- (id)schedule:(SEL)selector toTarget:(id)target withObject:(id)object;
- (id)schedule:(SEL)selector toTarget:(id)target withObject:(id)object 
                delayMS:(unsigned long)delay;
- (id)schedule:(SEL)selector toTarget:(id)target withObject:(id)object 
                delayMS:(unsigned long)delay count:(unsigned long)count
                periodMS:(unsigned long)period;
- (id)schedule:(SEL)selector toTarget:(id)target withObject:(id)object 
                count:(unsigned long)count periodMS:(unsigned long)period;
- (id)schedule:(SEL)selector toTarget:(id)target withObject:(id)object 
                count:(unsigned long)count periodMS:(unsigned long)period
                dropOutOK:(BOOL)dropFlag;
- (id)schedule:(SEL)selector toTarget:(id)target withObject:(id)object 
                delayMS:(unsigned long)delay count:(unsigned long)count
                periodMS:(unsigned long)period dropOutOK:(BOOL)dropFlag;
- (void)scheduleCompleted:(id)schedule;
- (BOOL)selectorOK:(SEL)selector toTarget:(id)target;

@end

