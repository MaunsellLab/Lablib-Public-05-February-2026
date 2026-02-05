//
// LLSystemUtil.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <AppKit/AppKit.h>
#import <sys/time.h>

typedef NS_ENUM(unsigned int, BeamSyncMode) {
    kDisableBeamSync = 0,
    kAutomaticBeamSync = 1,
    kForcedBeamSyncMode = 2
};

typedef NS_OPTIONS(unsigned int, LLMouseButtonDown) {
    kLLLeftMouseDown = 0x1,
    kLLRightMouseDown = 0x2,
    kLLOtherMouseDown = 0x4
};

@interface LLSystemUtil : NSObject {

}

+ (IOReturn)allowIdleSleep;
+ (NSMutableArray *)allBundlesWithExtension:(NSString *)extention appSubPath:(NSString *)appSubpath;
+ (long)busSpeedHz;                            // Return the speed of the system bus in Hz
+ (void)setBeamSynchronization:(long)mode;    // set beam synchronization (for 10.4)
+ (NSString *)formattedDateString:(NSDate *)date format:(NSString *)format;
+ (double)getTimeS;                            // Return the system time in seconds as a double
+ (IOReturn)preventIdleSleep;
+ (void)preventSleep;                            // Stop the computer from sleeping
+ (void)registerDefaultsFromFilePath:(NSString *)filePath defaults:(NSUserDefaults *)defaults;
+ (void)runAlertPanelWithMessageText:(NSString *)messageText informativeText:(NSString *)infoText;
+ (NSModalResponse)runAlertPanelWithMessageText:(NSString *)messageText informativeText:(NSString *)infoText
                    allowCancel:(BOOL)allowCancel;
+ (void)runAlertPanelWithMessageText:(NSString *)messageText informativeText:(NSString *)infoText
                    terminateAfter:(BOOL)terminate;
+ (BOOL)setThreadPriorityPeriodMS:(float)periodMS computationFraction:(float)computationFraction
                            constraintFraction:(float)constraintFraction;
+ (NSTimeInterval)timeFromNow:(long)timeMS;
+ (BOOL)timeIsPast:(NSTimeInterval)time;

@end
