//
// LLMCCDAQMonitor.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import "LLMCCDAQMonitor.h"
#import <Lablib/LLSystemUtil.h>

NSString *doWarnDriftKey = @"LL LLMCCDAQ Do Warn Drift";
NSString *driftLimitKey = @"LL LLMCCDAQ Drift Limit";

@implementation LLMCCDAQMonitor {
    BOOL                        alarmActive;
    LLMCCDAQMonitorValues         cumulative;
    NSString                    *descriptionString;                // First line in report
    NSString                    *IDString;                        // Short string for menu entry
    LLMCCDAQMonitorValues         previous;
    LLMCCDAQMonitorSettings        *settings;
}

- (void)checkWarnings {

    double sampleTimeMS, CPUMS, driftParts;
    NSString *messageString;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    SEL selector = NSSelectorFromString(@"doAlarm:");
    
    if (![defaults boolForKey:[self uniqueKey:doWarnDriftKey]] || previous.sequences < 1) {
        return;
    }
    
    CPUMS = previous.cumulativeTimeMS;
    sampleTimeMS = previous.samples * previous.AIPeriodMS;
    
    driftParts = ((sampleTimeMS + CPUMS) / 2)/(CPUMS - sampleTimeMS);
    if (fabs(driftParts) < [defaults integerForKey:[self uniqueKey:driftLimitKey]]) {
        NSLog(@"Warning: LLMCCDAQ clock drift is %d:%.0f relative to computer.", 
                    driftParts >= 0 ? 1 : -1, driftParts);
        NSLog(@"previous.samples: %ld", previous.samples);
        NSLog(@"previous.AIPeriodMS: %f", previous.AIPeriodMS);
        NSLog(@"previous.sequences: %ld", previous.sequences);
        NSLog(@"previous.cumulativeTimeMS: %f", previous.cumulativeTimeMS);
        if (!alarmActive && !settings.window.visible) {
            messageString = [NSString stringWithFormat:@"Warning: LLMCCDAQ clock drift is %d:%.0f relative to computer.",
                             driftParts >= 0 ? 1 : -1, driftParts];
            [self performSelectorOnMainThread:selector withObject:messageString waitUntilDone:NO];
        }
    }
}

- (void)configure {

    [settings showWindow:self];
}

- (void)doAlarm:(NSString *)message;
{
    NSAlert *theAlert;
    
    alarmActive = YES;
    theAlert = [[NSAlert alloc] init];
    theAlert.messageText = [NSString stringWithFormat:@"LLMCCDAQMonitor (%@)", self.IDString];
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

        settings = [[LLMCCDAQMonitorSettings alloc] initWithID:IDString monitor:self];
        [self initValues:&cumulative];
    }
    return self;
}

- (void)initValues:(LLMCCDAQMonitorValues *)pValues;
{
     pValues->samples = pValues->sequences = 0;
    pValues->cumulativeTimeMS = 0.0;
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

- (NSString *)valueString:(LLMCCDAQMonitorValues *)pValues {

    double sampleTimeMS, CPUMS;
    NSMutableString *string = [[NSMutableString alloc] init];
    
    CPUMS = pValues->cumulativeTimeMS;
    sampleTimeMS = pValues->samples * pValues->AIPeriodMS;
    [string appendString:[NSString stringWithFormat:
                @" Did %.0f ms of samples in %.0f ms (%.1f ms difference, 1:%.0f; ", 
                sampleTimeMS, CPUMS, CPUMS - sampleTimeMS, ((sampleTimeMS + CPUMS) / 2) /
                (CPUMS - sampleTimeMS)]];
    [string appendString:[NSString stringWithFormat:
                @"%.3f-%.3f ms period)\n\n Channel:", 
                pValues->cumulativeTimeMS / (pValues->samples + pValues->sequences), 
                pValues->cumulativeTimeMS / pValues->samples]];

    [string appendString:@"\n  Counts:"];

    [string appendString:@"\n   Per S:"];

    [string appendString:@"\n\n"];

    return [NSString stringWithString:string];
}

// Record the occurrence of an event.  This is the method that should be called 
// when the event being monitored occurs.

- (void)sequenceValues:(LLMCCDAQMonitorValues)current;
{
    previous = current;                                    // Save for the report
    cumulative.AIPeriodMS = current.AIPeriodMS;
     
    cumulative.sequences += current.sequences;
    cumulative.cumulativeTimeMS += current.cumulativeTimeMS;
    cumulative.samples += current.samples;
    
    [self checkWarnings];
    [[NSNotificationCenter defaultCenter] postNotificationName:kLLMonitorUpdated object:self];
}

// Because there may be many instances of some objects, we save using keys that are made
// unique by prepending the IDString

- (NSString *)uniqueKey:(NSString *)commonKey {

    return [NSString stringWithFormat:@"%@ %@", IDString, commonKey]; 
}

@end
