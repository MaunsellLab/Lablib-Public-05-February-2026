//
// LLIntervalMonitor.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//
// GMG 
//    modified so that when interval is set, less than and greater than alarms match interval
// bug fix regarding display of minrangeMS in valueString
// removed warnGreaterMSKey and warnLessMSKey (weren't being used)
// panel modified to display correct interval with setInterval is used

#import <Lablib/LLIntervalMonitor.h>
#import <Lablib/LLSystemUtil.h>

// --- Private helper class (no header) ---
@interface _LateFrame : NSObject
@property (nonatomic) double framePeriodMS;
@property (nonatomic) long frameCount;
+ (instancetype)withPeriodMS:(double)periodMS onFrame:(long)frame;
@end

@implementation _LateFrame
+ (instancetype)withPeriodMS:(double)periodMS onFrame:(long)frame;
{
    _LateFrame *s = [self new];
    s.framePeriodMS = periodMS;
    s.frameCount = frame;
    return s;
}
@end
// ----------------------------------------

#define kRangeMinLimitS    -0.010
#define kRangeMaxLimitS    0.010

NSString *doSuccessGreaterKey = @"LLDoSuccessGreater";
NSString *doSuccessLessKey = @"LLDoSuccessLess";
NSString *doWarnDisarmKey = @"LLDoWarnDisarm";
NSString *doWarnGreaterKey = @"LLDoWarnGreater";
NSString *doWarnLessKey = @"LLDoWarnLess";
NSString *doWarnSequentialKey = @"LLDoWarnSequential";
NSString *successLessCountKey = @"LLSuccessLessCount";
NSString *successLessMSKey = @"LLSuccessLessS";
NSString *successGreaterCountKey = @"LLSuccessGreaterCounter";
NSString *successGreaterMSKey = @"LLSuccessGreaterS";
NSString *warnGreaterCountKey = @"LLWarnGreaterCount";
NSString *warnLessCountKey = @"LLWarnLessCount";
NSString *warnSequentialCountKey = @"LLWarnSequentialCount";
NSString *standardKey = @"LLMonitorTarget";

@interface LLIntervalMonitor()
@property (nonatomic) NSMutableArray<_LateFrame *> *lateFrames;
@end

@implementation LLIntervalMonitor

// With the change to Metal LLVisualStimuli, visual stimuli are often presented as collection of synchronized
// stimuli that turn on and off at prespecified intervals. Consequenctly, the critical frames when a stimulus
// appears might be only a small portion of the total time.  The advanceTime method lets the stimulus controller
// restrict monitoring to only periods when the stimulus is present by advancing the time, but doing nothing else
// for frames when no stimulus is present.

- (void)advanceTime;
{
    lastTimeMS = [LLSystemUtil getTimeS] * 1000.0;            // get the time now
}

- (void)checkWarnings;
{
    NSString *messageString;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    SEL selector = NSSelectorFromString(@"doAlarm:");

    if (alarmActive || [defaults boolForKey:[self uniqueKey:doWarnDisarmKey]] || settings.window.visible) {
        return;
    }
    if ([defaults boolForKey:[self uniqueKey:doWarnGreaterKey]]) {
        if (greaterFailures >= [defaults integerForKey:[self uniqueKey:warnGreaterCountKey]]) {
            messageString = [NSString stringWithFormat:@"Warning: %ld intervals %.1f ms greater than average.",
                             greaterFailures, cumulativeValues.rangeMaxMS];
            [self performSelectorOnMainThread:selector withObject:messageString waitUntilDone:NO];
            greaterFailures = 0;
            return;
        }
    }
    if ([defaults boolForKey:[self uniqueKey:doWarnLessKey]]) {
        if (lessFailures >= [defaults integerForKey:[self uniqueKey:warnLessCountKey]]) {
            messageString = [NSString stringWithFormat:@"Warning: %ld intervals %.1f ms less than average.",
                             lessFailures, cumulativeValues.rangeMinMS];
            [self performSelectorOnMainThread:selector withObject:messageString waitUntilDone:NO];
            lessFailures = 0;
            return;
        }
    }
    if ([defaults boolForKey:[self uniqueKey:doWarnSequentialKey]]) {
        if (sequentialFailures >= [defaults integerForKey:[self uniqueKey:warnSequentialCountKey]]) {
            messageString = [NSString stringWithFormat:@"Warning: %ld sequences in a row have failed.",
                             sequentialFailures];
            [self performSelectorOnMainThread:selector withObject:messageString waitUntilDone:NO];
            sequentialFailures = 0;
            return;
        }
    }
}

- (void)configure;
{
    [settings showWindow:self];
}

- (void)doAlarm:(NSString *)message;
{
    NSAlert *theAlert;
    
    alarmActive = YES;
    theAlert = [[NSAlert alloc] init];
    theAlert.messageText = [NSString stringWithFormat:@"LLIntervalMonitor (%@)", [self IDString]];
    theAlert.informativeText = message;
    [theAlert addButtonWithTitle:NSLocalizedString(@"OK", @"Common OK")];
    [theAlert addButtonWithTitle:NSLocalizedString(@"Disarm Alarms", @"Disarm Hardware Alarm")];
    [theAlert addButtonWithTitle:NSLocalizedString(@"Change Settings", @"Change Alarm Settings")];
    switch ([theAlert runModal]) {
    case NSAlertSecondButtonReturn:                        // disarm alarms
        [[NSUserDefaults standardUserDefaults] setBool:NO forKey:[self uniqueKey:doWarnDisarmKey]];
        break;
    case NSAlertThirdButtonReturn:
        [self configure];                                // configure alarms
        break;
    case NSAlertFirstButtonReturn:                        // OK button, do nothing
    default:
        break;
    }
    alarmActive = NO;
}

- (NSString *)IDString;
{
    return IDString;
}

- (instancetype)initWithID:(NSString *)ID description:(NSString *)description;
{
    NSMutableDictionary *defaultSettings;

    if ((self = [super init]) != nil) {

        // ID must be set up before doing the default settings
        IDString = ID;
        descriptionString = description;

        // Set up all the default settings
        defaultSettings = [[NSMutableDictionary alloc] init];
        defaultSettings[[self uniqueKey:doSuccessGreaterKey]] = @YES;
        defaultSettings[[self uniqueKey:successGreaterCountKey]] = @0;
        defaultSettings[[self uniqueKey:successGreaterMSKey]] = @10.0f;

        defaultSettings[[self uniqueKey:doSuccessLessKey]] = @NO;
        defaultSettings[[self uniqueKey:successLessCountKey]] = @0;
        defaultSettings[[self uniqueKey:successLessMSKey]] = @10.0f;

        defaultSettings[[self uniqueKey:doWarnGreaterKey]] = @YES;
        defaultSettings[[self uniqueKey:warnGreaterCountKey]] = @100;

        defaultSettings[[self uniqueKey:doWarnLessKey]] = @YES;
        defaultSettings[[self uniqueKey:warnLessCountKey]] = @100;

        defaultSettings[[self uniqueKey:doWarnSequentialKey]] = @YES;
        defaultSettings[[self uniqueKey:warnSequentialCountKey]] = @3;
        
        defaultSettings[[self uniqueKey:doWarnDisarmKey]] = @YES;
        defaultSettings[[self uniqueKey:standardKey]] = @"mean";

        [[NSUserDefaults standardUserDefaults] registerDefaults:defaultSettings];

        // Default settings should be done before initializing values
        settings = [[LLIntervalMonitorSettings alloc] initWithID:IDString];
        [self initValues:&currentValues];
        [self initValues:&cumulativeValues];
        [self initValues:&lastValues];
        lastTimeMS = 0.0;
        _lateFrames = [NSMutableArray array];
   }
    return self;
}

- (void)initValues:(MonitorValues *)pValues;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    
    pValues->n = pValues->sum = pValues->sumsq = 0.0;
    pValues->overRange = pValues->underRange = 0.0;
    pValues->minValue = 1e100;
    pValues->maxValue = -1e100;
    pValues->rangeMaxMS = [defaults floatForKey:[self uniqueKey:successGreaterMSKey]];
    pValues->rangeMinMS = [defaults floatForKey:[self uniqueKey:successLessMSKey]];
}

- (BOOL)isConfigurable;
{
    return YES;
}

// Record the occurence of an event.  This is the method that should be called 
// when the event being monitored occurs.
- (BOOL)recordEvent;
{
    BOOL notLate = YES;
    double currentTimeMS = [LLSystemUtil getTimeS] * 1000.0;            // get the time now
    if (lastTimeMS != 0) {
        double deltaTimeMS = currentTimeMS - lastTimeMS;
        currentValues.n += 1.0;
        currentValues.sum += deltaTimeMS;
        currentValues.sumsq += deltaTimeMS * deltaTimeMS;
        currentValues.maxValue = MAX(currentValues.maxValue, deltaTimeMS);
        currentValues.minValue = MIN(currentValues.minValue, deltaTimeMS);
        double targetMS = (useTarget) ? targetIntervalMS : currentValues.sum / currentValues.n;
        if (deltaTimeMS > targetMS + currentValues.rangeMaxMS) {
            currentValues.overRange += 1.0;
            [self.lateFrames addObject:[_LateFrame withPeriodMS:deltaTimeMS onFrame:currentValues.n]];
            notLate = NO;
        }
        if (deltaTimeMS < targetMS - currentValues.rangeMinMS) {
            currentValues.underRange += 1.0;
        }
    }
    lastTimeMS = currentTimeMS;
    return notLate;
}

- (NSAttributedString *)report;
{
    float percentFailed;
    NSMutableString *textString;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

    textString = [[NSMutableString alloc] initWithString:descriptionString];
    if (sequenceCount == 0) {
        [textString appendString:@"\n\n(No interval sequences have been completed)"];
    }
    else {
        [textString appendString:[NSString stringWithFormat:@"\n\n%ld interval sequences completed",  sequenceCount]];
        if (testCount == 0) {
            [textString appendString:@"\nNo alarms have tested for successful completion"];
        }
        else {
            if (greaterFailures == 0) {
                [textString appendString:@"\n      No"];
                percentFailed = 0.0;
            }
            else {
                [textString appendString:[NSString stringWithFormat:@"\n    %ld of %ld ", greaterFailures, testCount]];
                percentFailed = greaterFailures * 100.0 / testCount;
            }
            [textString appendString:[NSString stringWithFormat:
                    @" sequences failed with more than %ld intervals %.1f ms longer than ",
                    (long)[defaults integerForKey:[self uniqueKey:successGreaterCountKey]], currentValues.rangeMaxMS]];
            [textString appendString:(useTarget) ? [NSString stringWithFormat:@"%.1f ms", targetIntervalMS] : @"mean"];
            [textString appendString:[NSString stringWithFormat:@" (%.2f%%)", percentFailed]];
            if (lessFailures == 0) {
                [textString appendString:@"\n      No"];
                percentFailed = 0.0;
           }
            else {
                [textString appendString:[NSString stringWithFormat:@"\n    %ld of %ld ", lessFailures, testCount]];
                percentFailed = lessFailures * 100.0 / testCount;
           }
            [textString appendString:[NSString stringWithFormat:
                      @" sequences failed with more than %ld intervals %.1f ms less than ",
                      (long)[defaults integerForKey:[self uniqueKey:successLessCountKey]], currentValues.rangeMinMS]];
            [textString appendString:(useTarget) ? [NSString stringWithFormat:@"%.1f ms", targetIntervalMS] : @"mean"];
            [textString appendString:[NSString stringWithFormat:@" (%.2f%%)", percentFailed]];
        }
        if (lastValues.n > 0) {
            [textString appendString:@"\n\nLast Sequence "];
            [textString appendString:[self valueString:&lastValues]];
        }
        [textString appendString:@"\n\nAll Sequences "];
        [textString appendString:[self valueString:&cumulativeValues]];
    }
    return [[NSAttributedString alloc] initWithString:textString];
}

// Reset clears the counters for a new sequence, but this is also the event that
// causes cumulative values to get incremented and tests for warnings to be run
- (void)reset;
{
    if (currentValues.n > 0) {                            // update the cumulative values
        cumulativeValues.n += currentValues.n;
        cumulativeValues.sum += currentValues.sum;
        cumulativeValues.sumsq += currentValues.sumsq;
        cumulativeValues.maxValue = MAX(currentValues.maxValue, cumulativeValues.maxValue);
        cumulativeValues.minValue = MIN(currentValues.minValue, cumulativeValues.minValue);
        cumulativeValues.overRange += currentValues.overRange;
        cumulativeValues.underRange += currentValues.underRange;
        sequenceCount++;
    }
    lastValues = currentValues;                            // save for reporting
    [self initValues:&currentValues];                       // clear for the next period
    lastTimeMS = 0.0;
    [[NSNotificationCenter defaultCenter] postNotificationName:kLLMonitorUpdated object:self];
    if ([NSThread isMainThread]) {
        [self checkWarnings];
    }
    else {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self checkWarnings];
        });
    }
    [self.lateFrames removeAllObjects];                     // clear the logging values
}

- (void)setTargetIntervalMS:(double)intervalMS;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    
    targetIntervalMS = intervalMS;
    useTarget = (targetIntervalMS > 0);
    if (useTarget) {
        [defaults setObject:[NSNumber numberWithFloat:targetIntervalMS] forKey:[self uniqueKey:successGreaterMSKey]];
        [defaults setObject:[NSNumber numberWithFloat:targetIntervalMS] forKey:[self uniqueKey:successLessMSKey]];
        cumulativeValues.rangeMaxMS=currentValues.rangeMaxMS=targetIntervalMS;
        cumulativeValues.rangeMinMS=currentValues.rangeMinMS=targetIntervalMS;
        [defaults setObject:[NSString stringWithFormat:@"%.1f",targetIntervalMS] forKey:[self uniqueKey:standardKey]];
    }
}

- (BOOL)success;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    BOOL result = YES;
    
    if (lastValues.n == 0) {
        sequentialFailures = 0;
        return result;
    }
    testCount++;
    if ([defaults boolForKey:[self uniqueKey:doSuccessGreaterKey]]) {
        if (lastValues.overRange > [defaults boolForKey:[self uniqueKey:successGreaterCountKey]]) {
            greaterFailures++;
            result = NO;
        }
    }
    if ([defaults boolForKey:[self uniqueKey:doSuccessLessKey]]) {
        if (lastValues.underRange > [defaults boolForKey:[self uniqueKey:successLessCountKey]]) {
            lessFailures++;
            result = NO;
        }
    }
    sequentialFailures = (result) ? 0 : sequentialFailures + 1;
//    if ([self.lateFrames count] > 0) {
//        NSString *lateString = @"LLIntervalMonitor late intervals: ";
//        for (_LateFrame *lateData in self.lateFrames) {
//            lateString = [lateString stringByAppendingFormat:@" (%ld, %.1f)", lateData.frameCount,
//                          lateData.framePeriodMS];
//        }
//        NSLog(@"%@", lateString);
//    }
    return result;
}

- (NSString *)valueString:(MonitorValues *)pValues;
{
    return [NSString  stringWithFormat:@"(%.0lf intervals):  mean = %.1lf ms\n\
   max = %.1lf ms (%.0lf intervals %.1lf ms longer than %@ ms%@)\n\
   min = %.1lf ms (%.0lf intervals %.1lf ms less than %@ ms%@)",
        pValues->n, pValues->sum / pValues->n,
        pValues->maxValue, pValues->overRange, pValues->rangeMaxMS,
        (useTarget) ? [NSString stringWithFormat:@"%.1f", targetIntervalMS] : @"mean",
        (pValues->overRange == 0) ? @"" : [NSString stringWithFormat:@"; 1:%.0f", pValues->n / pValues->overRange],
        pValues->minValue, pValues->underRange, pValues->rangeMinMS,
        (useTarget) ? [NSString stringWithFormat:@"%.1f", targetIntervalMS] : @"mean",
        (pValues->underRange == 0) ? @"" : [NSString stringWithFormat:@"; 1:%.0f", pValues->n / pValues->underRange]];
}

// Because there may be many instances of some objects, we save using keys that are made
// unique by prepending the IDString

- (NSString *)uniqueKey:(NSString *)commonKey;
{
    return [NSString stringWithFormat:@"%@ %@", IDString, commonKey]; 
}

@end
