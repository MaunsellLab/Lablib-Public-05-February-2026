//
// LLNIDAQMonitorSettings.h
// Lablib
//
// Copyright 2003-2025. All rights reserved.
//

@import AppKit;

@interface LLNIDAQMonitorSettings : NSWindowController {

}

- (instancetype)initWithID:(NSString *)ID monitor:(id)monitorID;
- (NSString *)uniqueKey:(NSString *)commonKey;

- (IBAction)changeDoWarnDrift:(id)sender;
- (IBAction)changeDriftLimit:(id)sender;
- (IBAction)resetCounters:(id)sender;

@end
