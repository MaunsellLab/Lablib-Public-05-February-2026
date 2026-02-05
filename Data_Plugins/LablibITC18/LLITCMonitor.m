//
// LLITCMonitor.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import "LLITCMonitor.h"
#import <Lablib/LLSystemUtil.h>

NSString *doWarnDriftKey = @"LL ITC Do Warn Drift";
NSString *driftLimitKey = @"LL ITC Drift Limit";

@implementation LLITCMonitor {
    BOOL                     alarmActive;
    ITCMonitorValues         cumulative;
    NSString                 *descriptionString;                // First line in report
    NSString                 *IDString;                        // Short string for menu entry
    ITCMonitorValues         previous;
    LLITCMonitorSettings     *settings;
}

- (void)checkWarnings;
{
    double ITCMS, CPUMS, driftParts;
    NSString *messageString;
    SEL selector = NSSelectorFromString(@"doAlarm:");

    if (![self success]) {
        ITCMS = previous.instructions * previous.instructionPeriodMS;
        CPUMS = previous.cumulativeTimeMS;
        driftParts = ((ITCMS + CPUMS) / 2)/(CPUMS - ITCMS);
        NSLog(@"Warning: ITC clock drift is %@1 tick per %.0f relative to computer.", 
                    driftParts >= 0 ? @"+" : @"-", fabs(driftParts));
        NSLog(@"previous.sequences: %ld", previous.sequences);
        NSLog(@"previous.instructions: %ld", previous.instructions);
        NSLog(@"previous.instructionPeriodMS: %f", previous.instructionPeriodMS);
        NSLog(@"previous.cumulativeTimeMS: %f", previous.cumulativeTimeMS);
        if (!alarmActive && !settings.window.visible) {
            messageString = [NSString stringWithFormat:
                             @"Warning: ITC clock drift is %@1 tick per %.0f relative to computer.",
                             driftParts >= 0 ? @"+" : @"-", fabs(driftParts)];
            [self performSelectorOnMainThread:selector withObject:messageString waitUntilDone:NO];
        }
    }
}

- (void)configure {

    [settings showWindow:self];
}

- (void)doAlarm:(NSString *)message;
{
    NSAlert *theAlert = [[NSAlert alloc] init];
    
    alarmActive = YES;
    theAlert.messageText = [NSString stringWithFormat:@"LLITCMonitor (%@)", self.IDString];
    [theAlert addButtonWithTitle:NSLocalizedString(@"OK", @"OK")];
    [theAlert addButtonWithTitle:NSLocalizedString(@"Disarm Alarm", @"Disarm Hardware Alarm")];
    [theAlert addButtonWithTitle:NSLocalizedString(@"Change Settings", @"Change Hardware Alarm Settings")];
    theAlert.informativeText = message;
    switch ([theAlert runModal]) {
        case NSAlertSecondButtonReturn:                        // disarm alarms
            [[NSUserDefaults standardUserDefaults] setBool:NO forKey:[self uniqueKey:doWarnDriftKey]];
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

- (NSString *)IDString {

    return IDString;
}

- (instancetype)initWithID:(NSString *)ID description:(NSString *)description {

    NSMutableDictionary *defaultSettings;

    if ((self = [super init]) != Nil) {

// ID must be set up before doing the default settings

        IDString = ID;
        descriptionString = description;

// Set up all the default settings

        defaultSettings = [[NSMutableDictionary alloc] init];
        defaultSettings[[self uniqueKey:doWarnDriftKey]] = @YES;
        defaultSettings[[self uniqueKey:driftLimitKey]] = @100;
        [[NSUserDefaults standardUserDefaults] registerDefaults:defaultSettings];

// Default settings should be done before initializing values

        settings = [[LLITCMonitorSettings alloc] initWithID:IDString monitor:self];
        [self initValues:&cumulative];
    }
    return self;
}

- (void)initValues:(ITCMonitorValues *)pValues {

    long index;
    
    pValues->samples = pValues->instructions = pValues->sequences = 0;
    pValues->cumulativeTimeMS = 0.0;
    for (index = 0; index < kLLITC18DigitalBits; index++) {
        pValues->timestampCount[index] = 0;
    }
    for (index = 0; index < kLLITC18ADChannels; index++) {
        pValues->ADMaxValues[index] = SHRT_MIN;
        pValues->ADMinValues[index] = SHRT_MAX;
    }
}

- (BOOL)isConfigurable {

    return YES;
}

- (NSAttributedString *)report {

    NSMutableString *textString;
    NSDictionary *attr;

    textString = [[NSMutableString alloc] initWithString:descriptionString];

    if (cumulative.sequences == 0) {
        [textString appendString:@"\n\n(No data sequences have been compiled)"];
    }
    else {
        [textString appendString:[NSString stringWithFormat:@"\n\n%ld sampling sequences completed\n\n", 
            cumulative.sequences]];
        if (previous.samples > 0) {
            [textString appendString:@"Last Sequence:\n\n"];
            [textString appendString:[self valueString:&previous]];
        }
        [textString appendString:@"All Sequences:\n\n"];
        [textString appendString:[self valueString:&cumulative]];
    }
    attr = [[NSDictionary alloc] initWithObjectsAndKeys:
                    [NSFont userFixedPitchFontOfSize:10], NSFontAttributeName, nil];
    return [[NSAttributedString alloc] initWithString:textString attributes:attr];
}

- (void)resetCounters {

    [self initValues:&cumulative];
    [[NSNotificationCenter defaultCenter] postNotificationName:kLLMonitorUpdated object:self];
}

- (NSString *)valueString:(ITCMonitorValues *)pValues {

    long index;
    double ITCMS, CPUMS;
    NSMutableString *string = [[NSMutableString alloc] init];
    
    ITCMS = pValues->instructions * pValues->instructionPeriodMS;
    CPUMS = pValues->cumulativeTimeMS;
    [string appendString:[NSString stringWithFormat:
                @" Did %.0f ms of samples in %.0f ms (%.1f ms difference, 1:%.0f; ", 
                ITCMS, CPUMS, CPUMS - ITCMS, ((ITCMS + CPUMS) / 2)/(CPUMS - ITCMS)]];
    [string appendString:[NSString stringWithFormat:
                @"%.3f-%.3f ms period)\n\n Channel:", 
                pValues->cumulativeTimeMS / (pValues->samples + pValues->sequences), 
                pValues->cumulativeTimeMS / pValues->samples]];
    for (index = 0; index < kLLITC18DigitalBits; index++) {
        if (pValues->timestampCount[index] > 0) {
            [string appendString:[NSString stringWithFormat:@" %8ld", index]];
        }
    }
    [string appendString:@"\n  Counts:"];
    for (index = 0; index < kLLITC18DigitalBits; index++) {
        if (pValues->timestampCount[index] > 0) {
            [string appendString:[NSString stringWithFormat:@" %8ld", pValues->timestampCount[index]]];
        }
    }
    [string appendString:@"\n   Per S:"];
    for (index = 0; index < kLLITC18DigitalBits; index++) {
        if (pValues->timestampCount[index] > 0) {
            [string appendString:[NSString stringWithFormat:@" %8.1f", pValues->timestampCount[index] /
                pValues->cumulativeTimeMS * 1000.0]];
        }
    }
    [string appendString:@"\n\n"];

    return [NSString stringWithString:string];
}

// Record the occurrence of an event.  This is the method that should be called 
// when the event being monitored occurs.

- (void)sequenceValues:(ITCMonitorValues)current {

    long index;
    
    previous = current;                                    // Save for the report
    cumulative.AIPeriodMS = current.AIPeriodMS;
    cumulative.instructionPeriodMS = current.instructionPeriodMS;
    
    cumulative.sequences += current.sequences;
    cumulative.cumulativeTimeMS += current.cumulativeTimeMS;
    cumulative.samples += current.samples;
    cumulative.instructions += current.instructions;
    
    for (index = 0; index < kLLITC18DigitalBits; index++) {
        cumulative.timestampCount[index] += current.timestampCount[index];
    }
    for (index = 0; index < kLLITC18ADChannels; index++) {
        cumulative.ADMaxValues[index] = MAX(cumulative.ADMaxValues[index], current.ADMaxValues[index]);
        cumulative.ADMinValues[index] = MIN(cumulative.ADMinValues[index], current.ADMinValues[index]);
    }

    [self checkWarnings];
    [[NSNotificationCenter defaultCenter] postNotificationName:kLLMonitorUpdated object:self];
}

- (BOOL)success;
{
    double ITCMS, CPUMS, driftParts;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    
    if (![defaults boolForKey:[self uniqueKey:doWarnDriftKey]] || previous.sequences < 1) {
        return YES;
    }
    ITCMS = previous.instructions * previous.instructionPeriodMS;
    CPUMS = previous.cumulativeTimeMS;
    driftParts = ((ITCMS + CPUMS) / 2)/(CPUMS - ITCMS);
    return (fabs(driftParts) >= [defaults integerForKey:[self uniqueKey:driftLimitKey]]);
}
// Because there may be many instances of some objects, we save using keys that are made
// unique by prepending the IDString

- (NSString *)uniqueKey:(NSString *)commonKey {

    return [NSString stringWithFormat:@"%@ %@", IDString, commonKey]; 
}

@end
