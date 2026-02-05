//
// LLSystemUtil.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLSystemUtil.h>
#import <sys/sysctl.h>
#import <mach/mach_init.h> 
#import <mach/thread_policy.h> 
#import <mach/thread_act.h>
#import <IOKit/pwr_mgt/IOPMLib.h>

static void preventSleepCallback(CFRunLoopTimerRef timer, void *info);
IOPMAssertionID assertionID;

@implementation LLSystemUtil
// Find all bundles in any application support folder that end with a given extension

+ (NSMutableArray *)allBundlesWithExtension:(NSString *)extention appSubPath:(NSString *)appSubpath;
{
    NSArray *librarySearchPaths = NSSearchPathForDirectoriesInDomains(NSLibraryDirectory,
                                                                      NSAllDomainsMask - NSSystemDomainMask, YES);
    NSMutableArray *bundleSearchPaths = [NSMutableArray array];
    for (NSString *currPath in librarySearchPaths) {
        [bundleSearchPaths addObject:[currPath stringByAppendingPathComponent:appSubpath]];
    }
    [bundleSearchPaths addObject:[NSBundle mainBundle].builtInPlugInsPath];

    NSMutableArray *allBundles = [NSMutableArray array];
    for (NSString *currPath in bundleSearchPaths) {
        NSDirectoryEnumerator *bundleEnum = [[NSFileManager defaultManager] enumeratorAtPath:currPath];
        if (bundleEnum) {
            NSString *currBundlePath;
            while (currBundlePath = [bundleEnum nextObject]) {
                if ([currBundlePath.pathExtension isEqualToString:extention]) {
                    [allBundles addObject:[currPath stringByAppendingPathComponent:currBundlePath]];
                }
            }
        }
    }
    return allBundles;
}

+ (long)busSpeedHz {

    int mib[2];
    unsigned int miblen;
    int busSpeed;
    size_t length;
    
    mib[0] = CTL_HW;
    mib[1] = HW_BUS_FREQ;
    miblen = 2;
    length = 4;
    sysctl(mib, miblen, &busSpeed, &length, NULL, 0);
    return busSpeed;
}

extern void CGSSetDebugOptions(int); 
extern void CGSDeferredUpdates(int);

+ (void)setBeamSynchronization:(long)mode;    // set beam synchronization (for 10.4)
{    
    CGSSetDebugOptions(mode ? 0 : 0x08000000);
    CGSDeferredUpdates((int)mode);
}

+ (NSString *)formattedDateString:(NSDate *)date format:(NSString *)format;
{
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    
    formatter.dateFormat = format;
    return [formatter stringFromDate:date];
}

+ (double)getTimeS {

    struct timeval tod;
    
    gettimeofday(&tod, NULL);
    return tod.tv_sec + tod.tv_usec * 1.0E-6;
}

+ (IOReturn)allowIdleSleep;
{
    return IOPMAssertionRelease(assertionID);
}

+ (IOReturn)preventIdleSleep;
{
    return IOPMAssertionCreateWithName(kIOPMAssertionTypeNoIdleSleep, kIOPMAssertionLevelOn,
                                       CFSTR("Knot is running"), &assertionID);
}

+ (void)preventSleep;
{
    CFRunLoopTimerRef timer;
    CFRunLoopTimerContext context = {0, NULL, NULL, NULL, NULL};
        
    timer = CFRunLoopTimerCreate(NULL, CFAbsoluteTimeGetCurrent(), 60, 0, 0, preventSleepCallback, &context);
    if (timer != NULL) {
        CFRunLoopAddTimer(CFRunLoopGetCurrent(), timer, kCFRunLoopCommonModes);
    }
}

+ (void)registerDefaultsFromFilePath:(NSString *)filePath defaults:(NSUserDefaults *)defaults;
{
    NSDictionary *userDefaultsValuesDict;
    
    userDefaultsValuesDict = [NSDictionary dictionaryWithContentsOfFile:filePath];
    if (userDefaultsValuesDict == nil) {
        [LLSystemUtil runAlertPanelWithMessageText:[self className] informativeText:[NSString stringWithFormat:
                    @"registerDefaultsFromFileName: Failed to parse file \"%@\"", filePath] terminateAfter:YES];
    }
    [defaults registerDefaults:userDefaultsValuesDict];
}

+ (void)runAlertPanelWithMessageText:(NSString *)messageText informativeText:(NSString *)infoText;
{
    [LLSystemUtil runAlertPanelWithMessageText:messageText informativeText:infoText terminateAfter:NO allowCancel:NO];
}

+ (NSModalResponse)runAlertPanelWithMessageText:(NSString *)messageText informativeText:(NSString *)infoText
                         allowCancel:(BOOL)allowCancel;
{
    return [LLSystemUtil runAlertPanelWithMessageText:messageText informativeText:infoText terminateAfter:NO
                                   allowCancel:allowCancel];
}

+ (void)runAlertPanelWithMessageText:(NSString *)messageText informativeText:(NSString *)infoText
                      terminateAfter:(BOOL)terminate;
{
    if (terminate) {
        infoText = [NSString stringWithFormat:@"%@ This error is fatal. Knot will quit.", infoText];
    }
    [LLSystemUtil runAlertPanelWithMessageText:messageText informativeText:infoText terminateAfter:terminate
                                   allowCancel:NO];
}

// Create and run an alert panel. Alerts may not run in some situations, such as within a -drawRect method.
// We revert to using NSLog if the alertDialog won't work.
+ (NSModalResponse)runAlertPanelWithMessageText:(NSString *)messageText informativeText:(NSString *)infoText
                      terminateAfter:(BOOL)terminate allowCancel:(BOOL)allowCancel;
{
    __block NSModalResponse theResponse = NSAlertFirstButtonReturn;
    // initializing an NSAlert involves window manager actions that can only happen on the main thread
    if ([NSThread isMainThread]) {
        NSAlert *theAlert = [[NSAlert alloc] init];
        theAlert.messageText = messageText;
        theAlert.informativeText = infoText;
        if (allowCancel && !terminate) {
            [theAlert addButtonWithTitle:@"OK"];
            [theAlert addButtonWithTitle:@"Cancel"];
        }
        theResponse = [theAlert runModal];
        if (terminate) {
            [NSApp terminate:self];
        }
    }
    else {  // can't make the following calls from the main thread
        dispatch_sync(dispatch_get_main_queue(), ^{
            NSAlert *theAlert = [[NSAlert alloc] init];
            theAlert.messageText = messageText;
            theAlert.informativeText = infoText;
            if (allowCancel && !terminate) {
                [theAlert addButtonWithTitle:@"OK"];
                [theAlert addButtonWithTitle:@"Cancel"];
            }
            [theAlert runModal];
            if (terminate) {
//                dispatch_async(dispatch_get_main_queue(), ^{
                    [NSApp terminate:self];
//                });
            }
        });
    }
    return theResponse;
}

//    SEL selector = NSSelectorFromString(@"runModal");
//    __block NSAlert *theAlert;
//
//    // initializing an NSAlert involves window manager actions that can only happen on the main thread
//    if ([NSThread isMainThread]) {
//        theAlert = [[NSAlert alloc] init];
//    }
//    else {
//        dispatch_sync(dispatch_get_main_queue(), ^{
//            theAlert = [[NSAlert alloc] init];
//        });
//    }
//    theAlert.messageText = messageText;
//    if (terminate) {
//        infoText = [NSString stringWithFormat:@"%@ This error is fatal. Knot will quit.", infoText];
//    }
//    if (allowCancel) {
//        [theAlert addButtonWithTitle:@"Cancel"];
//    }
//    theAlert.informativeText = infoText;
//    @try {
//        [theAlert performSelectorOnMainThread:selector withObject:nil waitUntilDone:(terminate || allowCancel)];
//    }
//    @catch (NSException *ex) {
//        NSLog(@"%@ %@", messageText, infoText);
//    }
//    if (terminate) {
//        dispatch_async(dispatch_get_main_queue(), ^{
//            [NSApp terminate:self];
//        });
//    }
//}

// Set the current (calling) thread's priority for real time performance.  The periodMS argument
// gives the lenght of the periods over which real time performance is evaluated (e.g., one video
// frame).  The computationFraction argument specifies the fraction of the period for which the 
// thread wants to hold the CPU.  The constraintFraction argument specifies the maximum fraction
// of the period during which the computationFraction must occur.
+ (BOOL)setThreadPriorityPeriodMS:(float)periodMS computationFraction:(float)computationFraction
                            constraintFraction:(float)constraintFraction {

    struct thread_time_constraint_policy TTCPolicy; 
    long result; 
    long busSpeedHz = [LLSystemUtil busSpeedHz];

    computationFraction = MIN(MAX(0.0, computationFraction), 1.0);
    constraintFraction = MIN(MAX(0.0, constraintFraction), 1.0);
    constraintFraction = MAX(constraintFraction, computationFraction);
    TTCPolicy.period = busSpeedHz * periodMS / 1000.0;                      // HZ/n
    TTCPolicy.computation = TTCPolicy.period * computationFraction;         // HZ/n;
    TTCPolicy.constraint = TTCPolicy.period * constraintFraction;           // HZ/n; 
    TTCPolicy.preemptible = YES;
    
    result = thread_policy_set(mach_thread_self(), THREAD_TIME_CONSTRAINT_POLICY, 
        (int *)&TTCPolicy,  THREAD_TIME_CONSTRAINT_POLICY_COUNT);
    return (result == KERN_SUCCESS); 
}

+ (NSTimeInterval)timeFromNow:(long)timeMS {

    return ([NSDate timeIntervalSinceReferenceDate] + timeMS / 1000.0);
}

+ (BOOL)timeIsPast:(NSTimeInterval)time {

    return ([NSDate timeIntervalSinceReferenceDate]  >= time);
}

static void preventSleepCallback(CFRunLoopTimerRef timer, void *info) {
    IOPMAssertionID assertID;
    CFStringRef reasonForActivity= CFSTR("Collecting Data");
    
    IOPMAssertionCreateWithName(kIOPMAssertionTypeNoDisplaySleep, kIOPMAssertionLevelOn, reasonForActivity,
                                                                        &assertID);
}

@end
