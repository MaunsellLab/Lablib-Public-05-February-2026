//
// LLSchedule.h
//
// Copyright 2002-2025. All rights reserved.
//

#import <Lablib/LLScheduleController.h>
#import <Lablib/LLScheduleSettings.h>

@interface LLSchedule : NSObject {

@protected
BOOL			abortFlag;
double            maximum;
double            minimum;
double            n;
NSDate 			*startDate;
NSLock			*statLock;
double			statUpdates;
double            sum;
double            sumsq;
}

@property (retain) LLScheduleSettings *settings;

- (void)abort;
- (LLSchedule *)initWithSettings:(LLScheduleSettings *)settings;
- (void)run;
- (void)updateStats:(BOOL)mustUpdate;

@end

