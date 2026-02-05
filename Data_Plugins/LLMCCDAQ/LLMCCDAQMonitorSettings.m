//
// LLMCCDAQMonitorSettings.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import "LLMCCDAQMonitorSettings.h"
#import "LLMCCDAQMonitor.h"

@implementation LLMCCDAQMonitorSettings {
    NSString *IDString;
    id monitor;
    
    IBOutlet NSButton         *resetButton;
    IBOutlet NSButton         *warnDriftButton;
    IBOutlet NSTextField      *driftLimitField;
}

- (IBAction)changeDoWarnDrift:(id)sender {

    [[NSUserDefaults standardUserDefaults] setInteger:[sender intValue]
                forKey:[self uniqueKey:doWarnDriftKey]];
}

- (IBAction)changeDriftLimit:(id)sender {

    [[NSUserDefaults standardUserDefaults] setInteger:[sender intValue] 
                forKey:[self uniqueKey:driftLimitKey]];
}

- (instancetype)initWithID:(NSString *)ID monitor:(id)monitorID {

    if ((self = [super initWithWindowNibName:@"LLMCCDAQMonitorSettings"]) != Nil) {
        IDString = ID;
        monitor = monitorID;
        self.window.title = IDString;             // Force window to load now
        self.windowFrameAutosaveName = [self uniqueKey:@"LLMCCDAQMonitorSettings"];
    }
    return self;
}

- (IBAction)resetCounters:(id)sender {

    [monitor resetCounters];
}

- (void)showWindow:(id)sender {

    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

    warnDriftButton.intValue = (int)[defaults integerForKey:[self uniqueKey:doWarnDriftKey]];
    driftLimitField.intValue = (int)[defaults integerForKey:[self uniqueKey:driftLimitKey]];
    [super showWindow:sender];
}

// Because there may be many instances of some objects, we save using keys that are made
// unique by prepending the IDString

- (NSString *)uniqueKey:(NSString *)commonKey {

    return [NSString stringWithFormat:@"%@ %@", IDString, commonKey]; 
}

@end
