//
//  LLSettingsController.h
//  Lablib
//
//  Created by John Maunsell on Sat Jun 14 2003.
//  Copyright 2017-2023. All rights reserved.
//

@import AppKit;

#define kLLSettingsChangedKey   @"LLSettingsChanged"
#define kLLActiveAppSettingsKey @"LLActiveAppSettings"

@interface LLSettingsController : NSWindowController {

}

@property BOOL matlabLaunching;

- (void)checkRunTimes:(long)subjectNumber;
- (void)configureForPlugin:(NSBundle *)thePlugin prefix:(NSString *)prefix;
- (void)incrementRunTimes:(long)subjectNumber minRunTime:(float *)pMinTimeS totalRunTime:(float *)pTotalTimeS;
- (void)saveSettings;
- (void)selectSettings;

- (IBAction)apply:(id)sender;
- (IBAction)deleteSettings:(id)sender;
- (IBAction)duplicateSettings:(id)sender;
- (IBAction)newPluginSettings:(id)sender;

@end
