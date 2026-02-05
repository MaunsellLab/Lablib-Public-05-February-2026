//
// LLSettingsController.h
// Lablib
//
// Copyright 2017-2026. All rights reserved.
//

#import <AppKit/AppKit.h>

#define kLLActiveAppSettingsKey @"LLActiveAppSettings"
#define kLLSettingsChangedKey   @"LLSettingsChanged"
#define kLLSubjectNumberKey     @"LLSubjectNumber"

@interface LLSettingsController : NSWindowController {

}

@property NSString *currentTaskPrefix;
@property BOOL matlabLaunching;

- (void)checkRunTimes:(long)subjectNumber;
- (void)configureForPlugin:(NSBundle *)thePlugin prefix:(NSString *)prefix;
- (void)incrementRunTimes:(long)subjectNumber minRunTime:(float *)pMinTimeS totalRunTime:(float *)pTotalTimeS;
- (void)readDayCounts:(NSArray<NSString *> *)countsKeys countsValues:(NSArray<NSValue *> *)countsValues;
- (void)readDayCounts:(NSArray<NSString *> *)countsKeys countsValues:(NSArray<NSValue *> *)countsValues forApp:(BOOL)forApp;
- (void)saveSettings;
- (void)selectSettings;
- (void)writeDayCounts:(NSArray<NSString *> *)countsKeys countsValues:(NSArray<NSValue *> *)countsValues;
- (void)writeDayCounts:(NSArray<NSString *> *)countsKeys countsValues:(NSArray<NSValue *> *)countsValues forApp:(BOOL)forApp;

- (IBAction)apply:(id)sender;
- (IBAction)deleteSettings:(id)sender;
- (IBAction)duplicateSettings:(id)sender;
- (IBAction)newPluginSettings:(id)sender;

@end
