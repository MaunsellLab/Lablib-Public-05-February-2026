//
// LLSchedule.m
//
// Copyright 2002-2025. All rights reserved.
//

#import <Lablib/LLSchedule.h>
#import <Lablib/LLScheduleController.h>

#define kAutoreleaseIntS    10

@implementation LLSchedule

- (void)abort {

    abortFlag = true;
}

- (LLSchedule *)initWithSettings:(LLScheduleSettings *)settings;
{
    if ((self = [super init])) {
        _settings = settings;
      }
       return self;
}

- (void)run;
{
    unsigned long index;
    double latencyS, delayS, periodS;
    NSDate *targetDate, *tempDate;

// Initialize and get the start time for this schedule

    @autoreleasepool {
        maximum = FLT_MIN;
        minimum = FLT_MAX;
        n = sum = sumsq = 0.0;
        startDate = [[NSDate alloc] initWithTimeIntervalSinceNow:0];
        delayS = self.settings.delayMS / 1000.0;
        periodS = self.settings.periodMS / 1000.0;

    // If there is a delay before the first execution, delay here

        if (delayS > 0) {
            targetDate = [startDate dateByAddingTimeInterval:delayS];
            if (targetDate.timeIntervalSinceNow > 0) {
                [NSThread sleepUntilDate:targetDate];
            }
            latencyS = -targetDate.timeIntervalSinceNow;
            n++;
            sum += latencyS;
            sumsq += latencyS * latencyS;
            maximum = MAX(maximum, latencyS);
            minimum = MIN(minimum, latencyS);
        }
        for (index = 0; index < self.settings.count || self.settings.count == 0; index++) {
             // Run the function one time

            self.settings.function(self.settings.target, self.settings.selector, self.settings.object);

    // If it is not yet time for the next execution, make the thread sleep

            targetDate = [startDate dateByAddingTimeInterval:(delayS + (index + 1) * periodS)];
            if (targetDate.timeIntervalSinceNow > 0) {
                [NSThread sleepUntilDate:targetDate];
            }
            latencyS = -targetDate.timeIntervalSinceNow;

    // If we are allowed to drop runs, and we are behind, skip the missed runs

            if (self.settings.dropOutOK) {
                while (latencyS >= periodS) {
                    index++;
                    latencyS -= periodS;
                }
            }
            n++;
            sum += latencyS;
            sumsq += latencyS * latencyS;
            maximum = MAX(maximum, latencyS);
            minimum = MIN(minimum, latencyS);

    // If it is time to update the statistics, do that now

            [self updateStats:NO];

    // Check for index overflow

            if (index == ULONG_MAX) {
                tempDate = [startDate dateByAddingTimeInterval:index * periodS];
                startDate = tempDate;
                index = 0;
            }
            if (abortFlag) {
                break;
            }
        }
        [self updateStats:YES];
        [self.settings.controller scheduleCompleted:self];
    }
}

// Pass the statistics back to the schedule controller.  If the mustUpdate flag is set,
// the update will be done. Otherwise it will only be done of the kStatUpdatePeriodMS has
// elapsed and the lock is available

- (void)updateStats:(BOOL)mustUpdate {

    if (mustUpdate) {
        [statLock lock];
    }
    else {
        if ((statUpdates + 1) * kStatUpdatePeriodS > -startDate.timeIntervalSinceNow) {
            return;
        }
        if (![statLock tryLock]) {
            return;
        }
    }
    *self.settings.pN += n;
    *self.settings.pSum += sum;
    *self.settings.pSumsq += sumsq;
    *self.settings.pMax = MAX(*self.settings.pMax, maximum);
    *self.settings.pMin = MIN(*self.settings.pMin, minimum);
    [statLock unlock];

    n = sum = sumsq = 0;
    statUpdates++;
}

@end
