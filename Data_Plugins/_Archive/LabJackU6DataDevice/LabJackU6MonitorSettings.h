//
// LabJackU6MonitorSettings.h
// Lablib
//
// Copyright 2016-2025. All rights reserved.
//

@import AppKit;

@interface LabJackU6MonitorSettings : NSWindowController {
}

- (instancetype)initWithID:(NSString *)ID monitor:(id)monitorID;
- (NSString *)uniqueKey:(NSString *)commonKey;

- (IBAction)changeDoWarnDrift:(id)sender;
- (IBAction)changeDriftLimit:(id)sender;
- (IBAction)resetCounters:(id)sender;

@end
