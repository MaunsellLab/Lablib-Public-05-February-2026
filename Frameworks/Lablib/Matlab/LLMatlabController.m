//
// LLMatlabController.m
// Lablib
//
// Copyright 2017-2026 All rights reserved.
//
/* Because Matlab is so slow to complete many of its functions, we process most Matlab commands asynchronounsly.
 We create a separate thread to dispatch commands to the Matlab engines. It's not clear that the Matlab engine is
 thread-safe (likely not), and in any case, we want most of our commands to happen in order and only after the
 previous command has completed (e.g., clearing the figure).  To handle this, we set up an NSMutableArray into
 which we load the commands (NSString *) sequentially.  This is handled through LLMatlabController evalString.

 Exceptions are made for Matlab engine evalString commands that require a responses. Those only occur in
 loadMatlabWorkspace. Those are done using the engine's evalString directly
 */

#import "LLMatlabEngine.h"
#import <Lablib/LLMatlabController.h>
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLSystemUtil.h>

#define kTrialStartEventName        @"trialStart"

@implementation LLMatlabController : NSObject

// The task must have defined all the task events with the dataDoc before the Matlab controller is activated

- (void)activate:(LLTaskPlugIn *)plugin;
{
    long index, event, stop;
    NSString *eventName;
    LLDataEventDef *eventDef;
    NSString *bundledEventPrefixes[] = {@"sample", @"eye", @"spike", @"timestamp", @"VBL", @"vbl", @"eStimData", nil};
    NSString *bundledEventStops[] = {@"calibration", @"zero", @"window", @"eyeCal", @"Break", nil};

    task = plugin;
    numEvents = task.dataDoc.numEvents;
    trialStartTime = -1;
    eventDef = [task.dataDoc eventNamed:kTrialStartEventName];
    trialStartEventCode = eventDef.code;
    trialEventCounts = calloc(numEvents, sizeof(long));             // count of each event in current trial

    // Make a dictionary, bundledEvents, for all the events that are to be bundled as samples or timestamps.
    // We use the event name as the key, and store an NSString as the object.  This NSString will be used to
    // compose the output string for the bundled data. Bundled events are written out as an array of values at the
    // end of each  trial.

    bundledString = [[NSMutableString alloc] init];
    bundledEvents = [[NSMutableDictionary alloc] init];
    for (event = 0; event < numEvents; event++) {
        eventDef = [task.dataDoc eventDefForCode:event];
        eventName = eventDef.name;
        for (index = 0; bundledEventPrefixes[index] != nil; index++) {
            if ([eventName hasPrefix:bundledEventPrefixes[index]]) {
                for (stop = 0; bundledEventStops[stop] != nil; stop++) {
                    if ([eventName rangeOfString:bundledEventStops[stop]
                                         options:NSCaseInsensitiveSearch].length != 0) {
                        break;
                    }
                }
                if (bundledEventStops[stop] == nil) {
                    bundledEvents[eventName] = [[NSMutableString alloc] init];
                }
                break;
            }
        }
    }
    if (task.matlabEngine.launching) {
        [task.controlPanel setTaskModeButtonEnabled:0];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:NSSelectorFromString(@"launchFinished")
                                                     name:kLLMatlabDidLaunchKey object:nil];
    }
    if (task.matlabEngine != nil) {
        [task.matlabEngine addMatlabPathForPlugin:plugin.name];
        [self checkMatlabDataPath:nil];
        [self loadMatlabWorkspace];
        [task.dataDoc addObserver:self];
        self.evalThread = [[NSThread alloc] initWithTarget:self selector:@selector(doEvalString) object:nil];
        [self.evalThread start];
    }
}

- (void)checkMatlabDataPath:(NSString *)dirName;
{
    BOOL exists, isDir;
    NSError *error;
    NSString *path;

    if (dirName == nil) {
        path = [self dataPathWithSubject:subjectNumber subFolder:nil];
    }
    else {
        path = [self dataPathWithSubject:subjectNumber subFolder:dirName];
    }
    exists = [fileManager fileExistsAtPath:path isDirectory:&isDir];
    if (!exists) {                                              // guarantee that the directory will be there
        [fileManager createDirectoryAtPath:path withIntermediateDirectories:YES attributes:nil error:&error];
    }
    else if (!isDir) {
        NSLog(@"LLMatlabController: openMatlabDataFile, %@ is not a directory", path);
        exit(1);
    }
}

- (void)clearMatlabData:(NSWindow *)theWindow;
{
    NSAlert *theAlert = [[NSAlert alloc] init];
    [theAlert setInformativeText:[NSString stringWithFormat:
                    @"Really clear all of today's data for subject ""%ld""? This cannot be undone.", subjectNumber]];
    [theAlert addButtonWithTitle:NSLocalizedString(@"Delete", @"Common Delete")];
    [theAlert addButtonWithTitle:NSLocalizedString(@"Cancel", @"Common Cancel")];
    [theAlert beginSheetModalForWindow:theWindow completionHandler:^(NSInteger result) {
        if (result == NSAlertFirstButtonReturn) {
            NSFileManager *fM = [NSFileManager defaultManager];
            NSString *path = [NSString stringWithFormat:@"%@/%@.mat",
                              [self dataPathWithSubject:self->subjectNumber subFolder:@"MatFiles"],
                              [self->dateFormatter stringFromDate:[NSDate date]]];
            if ([fM fileExistsAtPath:path]) {
                NSError *error;
                [fM removeItemAtPath:path error:&error];
            }
            [self loadMatlabWorkspace];
            self.initializedForSubject = NO;
            [self initWorkspace];
        }
    }];
}

// Return a string after converting C-style subscripts ([0])
// to Matlab-style subscripts ((1)).  We determine that something is a C-style subscript
// if: 1) a '[' followed by a ']'; there is no ' ' immediately preceding the '['; and
// 3) there are only digits between the '[' and ']'.

- (NSMutableString *)convertToMatlabString:(NSString *)eventString;
{
    int subscript;
    NSRange leftBracketRange, rightBracketRange;
    NSScanner *scanner;
    NSMutableString *convertedString = nil;

    for (;;) {
        leftBracketRange = [eventString rangeOfString:@"["];
        if (leftBracketRange.location == NSNotFound) {
            break;
        }
        rightBracketRange = [eventString rangeOfString:@"]"];
        if (rightBracketRange.location == NSNotFound) {
            break;
        }
        if (rightBracketRange.location < leftBracketRange.location) {
            break;
        }
        if (leftBracketRange.location == 0) {
            break;
        }
        if ([eventString characterAtIndex:(leftBracketRange.location - 1)] == ' ') {
            break;
        }
        if ([[eventString substringWithRange:NSMakeRange(leftBracketRange.location,
                                                         rightBracketRange.location - leftBracketRange.location)]
             rangeOfString:@" "].location != NSNotFound) {
            break;
        }
        scanner = [NSScanner scannerWithString:[eventString
                                                substringWithRange:NSMakeRange(leftBracketRange.location + 1,
                                                rightBracketRange.location - leftBracketRange.location - 1)]];
        [scanner scanInt:&subscript];
        convertedString = [NSMutableString stringWithFormat:@"%@(%d)%@",
                       [eventString substringWithRange:NSMakeRange(0, leftBracketRange.location)],
                       subscript + 1,
                       [eventString substringWithRange:NSMakeRange(rightBracketRange.location + 1,
                       (eventString.length - rightBracketRange.location - 1))]];
    }
    if (convertedString == nil) {
        convertedString = [NSMutableString stringWithString:eventString];
    }
    return convertedString;
}

- (NSString *)dataPathWithSubject:(long)subjectNum subFolder:(NSString *)subDir;
{
    NSString *dataPath, *dataFolder, *theKey;
    IMP imp;
    SEL selector = NSSelectorFromString(@"currentDataKey");

    if ([[task host] respondsToSelector:selector]) {
        imp = [[task host] methodForSelector:selector];
        NSString *(*func)(id, SEL, ...) = (void *)imp;
        theKey = func([task host], selector);
        dataFolder = [[NSUserDefaults standardUserDefaults] objectForKey:theKey];
    }
    else {
        dataFolder = @"/Users/Shared/Data/;";
    }
    dataPath = [NSString stringWithFormat:@"%@%@%ld/%@", dataFolder,
                ([dataFolder characterAtIndex:[dataFolder length] - 1] != '/') ? @"/" : @"",
                subjectNum,
                (subDir != nil) ? subDir : @""];
    return dataPath;
}

- (void)deactivate;
{
    if (task.matlabEngine != nil) {
        [self saveMatlabWorkspace];
        [self evalString:@"clear all; close all;"];
        while (self.evalStringQueue.count > 0) {};
        [self.evalThread cancel];
        while (![self.evalThread isFinished]) {};
        self.evalThread = nil;
        [task.dataDoc removeObserver:self];
        [NSThread sleepForTimeInterval:0.1];
    }
    free(trialEventCounts);
}

// Save fields that will be needed once the Matlab engine has finished launching

- (void)deferredSubjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    self.subjectData = eventData;
    self.subjectTime = eventTime;
}

- (SubjectChangeType)doSubjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    NSString *path;
    long newNumber = *(long *)eventData.bytes;
    SubjectChangeType result = kSubjectDefault;

    if (task.matlabEngine.launching) {
        [self deferredSubjectNumber:eventData eventTime:eventTime];  // wait for Matlab engine to finish launching
        return result;
    }

    // It is possible (likely?) that we will call loadMatlabWorkspace below. loadMatlabWorkspace runs some
    // synchronous calls to the Matlab engine (to process its replies). It is absolutely essential that we complete
    // the saveMatlabWorkspace before the loadMatlabWorkspace is called.  For that reason, we must not use
    // [self saveMatlabWorkspace], and must instead complete those commands synchronousely

    if (newNumber != subjectNumber) {                               // save current Matlab data when subject changes
        [self checkMatlabDataPath:@"MatFiles"];
        path = [NSString stringWithFormat:@"%@/%@.mat", [self dataPathWithSubject:subjectNumber subFolder:@"MatFiles"],
                [dateFormatter stringFromDate:[NSDate date]]];
        [self.evalLock lock];
        [task.matlabEngine evalString:[NSString stringWithFormat:@"save '%@'", path]];
        [self.evalLock unlock];
        self.initializedForSubject = -1;
    }
    if (newNumber != self.initializedForSubject) {                  // initialize new subject if we haven't already
        result = kSubjectReset;
        self.initializedForSubject = subjectNumber = newNumber;
        if ([self loadMatlabWorkspace]) {                           // if there is a workspace to load, load it
            [self processFileEventNamed:@"subjectNumber" eventData:eventData eventTime:eventTime];
            [task.settingsController checkRunTimes:newNumber];      // need to clear run times?
        }
        else {                                                      // if not, clear the current workspace
            [self evalString:@"file.startTimeVec = now;"];          // set time base for this subject
            result = kSubjectPostAndReset;
        }
    }
    else {
        [self processFileEventNamed:@"subjectNumber" eventData:eventData eventTime:eventTime];
    }
    return result;
}

// A separate NSThread for executing calls to the Matlab engine.  Matlab is so slow that it can easily lose ground
// when the task is running. Refreshing the display typically takes several seconds.  We identify those commands,
// and skip them when there are other instances in the command queue, only executing the final one

- (void)doEvalString;
{
    long index;
    NSString *theString, *nextString, *returnString;

    @autoreleasepool {
        for (;;) {
            while (self.evalStringQueue.count > 0) {
                [self.evalLock lock];
                theString = [self.evalStringQueue objectAtIndex:0];
                [self.evalStringQueue removeObjectAtIndex:0];
                if ([theString hasPrefix:@"dParams = "]) {
                    for (index = 0; index < self.evalStringQueue.count; index++) {
                        nextString = [self.evalStringQueue objectAtIndex:index];
                        if ([nextString hasPrefix:@"dParams = "]) {
                            theString = nil;
                            break;
                        }
                    }
                }
                [self.evalLock unlock];
                if (theString != nil) {
                    returnString = [task.matlabEngine evalString:theString];
                    if ([returnString isEqualToString:@">> "]) {
                        returnString = nil;
                    }
                }
            }
            if (self.evalThread.cancelled) {
                [NSThread exit];
            }
            [NSThread sleepForTimeInterval:0.1];
        }
    }
}

- (void)evalString:(NSString *)theString;
{
    if (task.matlabEngine != nil) {
        [self.evalLock lock];
        [self.evalStringQueue addObject:theString];
        [self.evalLock unlock];
    }
}

- (instancetype)initWithMatFile:(NSString *)fileName subjectNumber:(long)number;
{
    if ((self = [super init]) != nil) {
        matFileName = fileName;
        _evalStringQueue = [[NSMutableArray alloc] init];
        _evalLock = [[NSLock alloc] init];
        matlabScriptCommand = [[NSString alloc] initWithFormat:@"dParams = %@(dParams, file, trials);", matFileName];
        matlabInitScriptCommand = [[NSString alloc]
                initWithFormat:@"clear all; close all; dParams = []; dParams = %@(dParams);", matFileName];
        subjectNumber = number;
        _initializedForSubject = -1;
        dateFormatter = [[NSDateFormatter alloc] init];
        fileManager = [[NSFileManager alloc] init];
        dateFormatter.dateFormat = @"yyyy-MM-dd";
    }
    return self;
}

- (void)initWorkspace;
{
    NSLog(@"LLMatlabController: Warning -- initWorkspace has not been overridden");
}

- (void)launchFinished;
{
    NSLog(@"LLMatlabController: -launchFinished");
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    if (self.subjectData != nil && self.subjectTime != nil) {
        [self subjectNumber:self.subjectData eventTime:self.subjectTime];
    }
    self.subjectData = nil;
    self.subjectTime = nil;
    [task.controlPanel setTaskModeButtonEnabled:1];
}

// NB: Unlike all other functions, command in loadMatlabWorkspace are executed synchronously, in direct communication
// with the Matlab engine
- (BOOL)loadMatlabWorkspace;
{
    BOOL exists, isDir;
    long e;
    NSRange stringRange;
    NSScanner *aScanner;
    NSString *path, *replyString;

    if (task.matlabEngine.launching) {
        return NO;
    }
    [self checkMatlabDataPath:@"MatFiles"];
    path = [NSString stringWithFormat:@"%@/%@.mat", [self dataPathWithSubject:subjectNumber subFolder:@"MatFiles"],
            [dateFormatter stringFromDate:[NSDate date]]];
    exists = [fileManager fileExistsAtPath:path isDirectory:&isDir];

    [self.evalLock lock];               // lock so that we don't collide with asynchronous commands to the engine
    [task.matlabEngine evalString:matlabInitScriptCommand];             // clear the current Matlab workspace
    trialNum = 0;                                                       // default to no trials loaded
    if (exists && !isDir) {
        [task.matlabEngine evalString:[NSString stringWithFormat:@"load '%@'", path]];
        replyString = [task.matlabEngine evalString:@"exist('trials', 'var')" postResult:NO]; // returns ">> ans =    1 " (or 0)
        if ([replyString containsString:@"1"]) {                       // file has trials
            replyString = [task.matlabEngine evalString:@"length(trials)" postResult:NO];
            stringRange = [replyString rangeOfString:@">> ans ="];
            if (stringRange.location != NSNotFound) {
                replyString = [replyString substringFromIndex:stringRange.location + stringRange.length];
                aScanner = [NSScanner scannerWithString:replyString];
                [aScanner scanInteger:&trialNum];
            }
            [task.matlabEngine evalString:matlabScriptCommand];                    // display the data
        }
        else {                                                          // no trials, count as empty
            [task.matlabEngine evalString:matlabInitScriptCommand];     // flush the (header) data
            [self initWorkspace];
            exists = NO;                                                // flag as "non-existent"
        }
    }
    [self.evalLock unlock];
    for (e = 0; e < numEvents; e++) {                                   // clear any trial event counts;
        trialEventCounts[e] = 0;
    }
    return (exists && !isDir);
}

- (BOOL)matlabCaughtUp;
{
    return self.evalStringQueue.count == 0;
}

- (BOOL)matlabFileExists;
{
    BOOL exists, isDir;
    NSString *path;

    path = [self dataPathWithSubject:subjectNumber subFolder:@"MatFiles"];
    [fileManager fileExistsAtPath:path isDirectory:&isDir];
    path = [path stringByAppendingString:[NSString stringWithFormat:@"/%@.mat", [dateFormatter stringFromDate:[NSDate date]]]];
    exists = [fileManager fileExistsAtPath:path isDirectory:&isDir];
    return exists && !isDir;
}

- (NSString *)matlabFileName;
{
    NSString *fileName;

    if (subjectNumber == -1) {
        NSLog(@"MatlabController: openMatlabDataFile, no subject number specified");
        return nil;
    }
    fileName = [NSString stringWithFormat:@"%@/%@.mat", [self dataPathWithSubject:subjectNumber subFolder:@"MatFiles"],
            [dateFormatter stringFromDate:[NSDate date]]];
    return fileName;
}

- (void)postFileEvents;
{
}

// Convert a DataEvent into strings for Matlab to evaluate

- (void)processEventNamed:(NSString *)eventName eventData:(NSData *)eventData eventTime:(NSNumber *)eventTime
                                                            prefix:(NSString *)prefix;
{
    long e;
    unsigned long string;
    LLDataEventDef *eventDef;
    NSString *suffix, *dataString;
    NSMutableString *bufferString, *eventString;
    NSArray *eventStrings;
    NSRange stringRange;
    LLDataEvent *theEvent = [[LLDataEvent alloc] init];

    static BOOL multiStringWarned = NO;
    static BOOL warned = NO;

    // We allow names to have ":*" appended, so that we can use "_cmd" to get the event name in the event method.
    // Strip off any colon and subsequent text

    stringRange = [eventName rangeOfCharacterFromSet:[NSCharacterSet characterSetWithCharactersInString:@":"]];
    if (stringRange.length > 0) {
        eventName = [eventName substringToIndex:stringRange.location];
    }
    eventDef = [task.dataDoc eventNamed:eventName];
    theEvent.data = eventData;
    theEvent.time = eventTime.unsignedLongValue;
    theEvent.trialTime = (trialStartTime == -1) ? -1 : theEvent.time - trialStartTime;

    // trialStart is always used as the boundary between trials. We write all the buffered values out, and then clear
    // buffers to start the next trial.

    if (eventDef.code == trialStartEventCode) {
        [self writeBundledData];                                // write out buffered data
        for (e = 0; e < numEvents; e++) {
            trialEventCounts[e] = 0;
        }
        trialNum++;
        trialStartTime = eventTime.unsignedLongValue;
        eventString = [self convertToMatlabString:
                       [NSString stringWithFormat:@"trials(%ld).trialStartTime = %ld;", trialNum, trialStartTime]];
        [self evalString:eventString];
    }
    
    // Some plugin components need "trial" events before the start of the first trial, when trialNum == 0.  That
    // annoys Matlab, which used 1-based indexing.  If trialNum == 0 and this is a trial event (other than the
    // trial start event), stop handling it.
    
    else if ([prefix hasPrefix:@"trials("] && trialNum == 0) {
        return;
    }

    // If this is a bundled event, bundle it.  -eventDataElementsAsString returns a space-separated list of
    // formatted data values.  We append these to the appropriate string.  Later, at the next trialStart
    // event, we will use this string to create a Matlab command to make an array, using -writeBundledDataToMatlab.

    else if ((bufferString = bundledEvents[eventDef.name]) != nil) {  //
        if (trialNum > 0) {                                        // no bundled events before first trial
            if ((dataString = [eventDef eventDataElementsAsString:theEvent]) != nil) {
                [bufferString appendString:dataString];
            }
            else if (!warned) {
                [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
                    [NSString stringWithFormat:
                     @"processEventNamed: Can't bundle data of type\"%@\", doing nothing.", eventDef.name]];
                warned = YES;
            }
        }
    }

    // If it is not a special case, handle it in the standard way, which will differ depending on whether
    // there is more than one instance of this event per trial. We have no way to handle multiple string events
    // in one trial, so those are rejected.

    else {
        if ((trialEventCounts[eventDef.code] == 0) || !eventDef.stringData) {
            suffix = (trialEventCounts[eventDef.code] == 0 || [prefix hasPrefix:@"file"] )
                    ? nil : [NSString stringWithFormat:@"(%ld)",trialEventCounts[eventDef.code] + 1];
            eventStrings = [eventDef eventDataAsStrings:theEvent prefix:nil suffix:suffix];
            eventString = [NSMutableString stringWithString:@""];
            for (string = 0; string < eventStrings.count; string++) {
                [eventString appendString:[self convertToMatlabString:
                               [NSString stringWithFormat:@"%@%@;%@", prefix, eventStrings[string],
                               (string < eventStrings.count - 1) ? @"\n" : @""]]];
            }
            [self evalString:eventString];
        }
        else if (!multiStringWarned) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText: [NSString stringWithFormat:
                    @"processEventNamed: Can't handle multiple string events (\"%@\") within a trial", eventDef.name]];
            multiStringWarned = YES;
        }
    }
    trialEventCounts[eventDef.code]++;
}

- (void)processFileEventNamed:(NSString *)eventName eventData:(NSData *)data eventTime:(NSNumber *)time;
{
    [self processEventNamed:eventName eventData:data eventTime:time prefix:@"file."];
}

- (void)processTrialEventNamed:(NSString *)eventName eventData:(NSData *)data eventTime:(NSNumber *)time;
{
    [self processEventNamed:eventName eventData:data eventTime:time
                     prefix:[NSString stringWithFormat:@"trials(%ld).", trialNum]];
}

- (void)reset;
{
}

- (void)saveFigureAsPDF;
{
    NSString *path;

    [self checkMatlabDataPath:@"PDFs"];
    path = [NSString stringWithFormat:@"%@/%@.pdf", [self dataPathWithSubject:subjectNumber subFolder:@"PDFs"],
            [dateFormatter stringFromDate:[NSDate date]]];
    [self evalString:[NSString stringWithFormat:@"saveFigureAsPDF(1, '%@')", path]];
}

- (void)saveMatlabWorkspace;
{
    NSString *path;

    [self checkMatlabDataPath:@"MatFiles"];
    path = [NSString stringWithFormat:@"%@/%@.mat", [self dataPathWithSubject:subjectNumber subFolder:@"MatFiles"],
            [dateFormatter stringFromDate:[NSDate date]]];
    [self evalString:[NSString stringWithFormat:@"save '%@'", path]];
}

- (void)subjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
}

- (void)version:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self processFileEventNamed:NSStringFromSelector(_cmd) eventData:eventData eventTime:eventTime];
}

/*
 Some types of data (e.g. samples) are not written as individual Matlab commands, but are instead
 collected throughout a trial and then bundled into a single Matlab command that creates an array.
 The types that fall in this category are determined by the lists *bundledEventPrefixes[] and
 *bundledEventStops[] in -processEvent.  -writeBundledDataToMatlab does the bundling, using
 strings of comma-separate values (one for each event type) that was composed during the pass through the trial.
 */

- (void)writeBundledData;
{
    NSString *prefix = [NSString stringWithFormat:@"trials(%ld).", trialNum];
    NSEnumerator *enumerator = [bundledEvents keyEnumerator];
    NSString *key;
    while ((key = [enumerator nextObject])) {
        NSMutableString *bundleString = bundledEvents[key];
        if (bundleString.length != 0) {
            NSArray *valueStrings = [bundleString componentsSeparatedByString:@","];
            long values = valueStrings.count - 1;                // extra "," leaves blank string at end
            LLDataEventDef *def = [task.dataDoc eventNamed:key];            // get event definition
            NSMutableString *matlabString = [NSMutableString stringWithFormat:@"%@%@ = [", prefix, def.name];
            for (long v = 0; v < values; v++) {
                [matlabString appendString:[NSString stringWithFormat:@"%@ ", valueStrings[v]]];
                if (((v % 2000) == 0) && (v > 0)) {            // command too long for poor old Matlab
                    [matlabString appendString:[NSString stringWithFormat:@"];\n%@%@ = [%@%@ ",
                                                prefix, def.name, prefix, def.name]];
                }
                if (((v % 25) == 0) && (v > 0)) {            // line too long for poor old Matlab
                    [matlabString appendString:[NSString stringWithFormat:@" ...\n"]];
                }
            }
            [matlabString appendString:@"];\n"];                // terminate Matlab command
            [self evalString:matlabString];
            [bundleString setString:@""];
            bundledEvents[key] = bundleString;           // clear for the next trial;
        }
    }
}

@end
