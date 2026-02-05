//
// LLScheduleSettings.h
// Lablib
//
// Copyright 2018-2025 All rights reserved.
//

#import <Lablib/LLScheduleController.h>

@interface LLScheduleSettings : NSObject

@property (retain) LLScheduleController *controller;  // LLScheduleController
@property unsigned long count;                   // number of times the method is run
@property unsigned long delayMS;                 // delay in ms before method's first run
@property BOOL dropOutOK;                        // do not need to run every cycle
@property void (*function)(id, SEL, ...);        // function version of target and selector
@property (retain) NSLock *lock;                  // lock
@property (retain) id object;                     // optional argument for method
@property unsigned long periodMS;                // period of method run in ms
@property double *pMax;                          // pointers to update with scheduling stats
@property double *pMin;
@property double *pN;
@property double *pSum;
@property double *pSumsq;
@property SEL selector;                          // selector for method in target
@property (copy) id target;                       // target of the scheduled method

- (instancetype)initWithTarget:(id)target andSelector:(SEL)selector;

@end
