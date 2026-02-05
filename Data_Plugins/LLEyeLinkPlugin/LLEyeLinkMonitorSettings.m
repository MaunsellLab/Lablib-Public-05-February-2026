//
// LLEyeLinkMonitorSettings.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import "LLEyeLinkMonitorSettings.h"
#import "LLEyeLinkMonitor.h"

@implementation LLEyeLinkMonitorSettings
{
    NSString *IDString;
    id monitor;
    
    IBOutlet NSButton         *resetButton;
    IBOutlet NSButton         *warnDriftButton;
    IBOutlet NSTextField      *driftLimitField;
}

- (IBAction)changeDoWarnDrift:(id)sender {

    [[NSUserDefaults standardUserDefaults] setInteger:[sender intValue]
                forKey:[self uniqueKey:kDoWarnDriftKey]];
}

- (IBAction)changeDriftLimit:(id)sender {

    [[NSUserDefaults standardUserDefaults] setInteger:[sender intValue] 
                forKey:[self uniqueKey:kDriftLimitKey]];
}

- (instancetype)initWithID:(NSString *)ID monitor:(id)monitorID {

    if ((self = [super initWithWindowNibName:@"LLEyeLinkMonitorSettings"]) != Nil) {
        IDString = ID;
        monitor = monitorID;
        self.window.title = IDString;             // Force window to load now
        self.windowFrameAutosaveName = [self uniqueKey:@"LLEyeLinkMonitorSettings"];
    }
    return self;
}

- (IBAction)resetCounters:(id)sender {

    [monitor resetCounters];
}

- (void)showWindow:(id)sender {

    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

    warnDriftButton.intValue = (int)[defaults integerForKey:[self uniqueKey:kDoWarnDriftKey]];
    driftLimitField.intValue = (int)[defaults integerForKey:[self uniqueKey:kDriftLimitKey]];
    [super showWindow:sender];
}

// Because there may be many instances of some objects, we save using keys that are made
// unique by prepending the IDString

- (NSString *)uniqueKey:(NSString *)commonKey {

    return [NSString stringWithFormat:@"%@ %@", IDString, commonKey]; 
}

@end
