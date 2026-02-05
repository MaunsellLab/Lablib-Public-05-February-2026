//
// LLDataDoc.m
// Lablib
//
// Copyright 2016-2026. All rights reserved.
//

@import UniformTypeIdentifiers;
#import <Lablib/LLDataDoc.h>
#import <Lablib/LLStandardFileNames.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLSystemUtil.h>

#define    kDefaultThreadingThreshold    8192

static BOOL warned = NO;

@implementation LLDataDoc

+ (BOOL)autosavesInPlace {
    return YES;
}

- (void) addObserver:(id)anObserver {

    if ([observerArray indexOfObject:anObserver] == NSNotFound) {
        [observerLock lock];
        [observerArray addObject:anObserver];
        [observerLock unlock];
    }
}

- (BOOL)createDataFile;
{
    NSDictionary *attr;
    NSFileManager *manager;
    NSSavePanel *savePanel;
    NSURL *fileURL;

    manager = [NSFileManager defaultManager];
    
// First find or create the default data dir

    if (useDefaultDir) {
        if ([LLStandardFileNames defaultDirPath] == nil) {
            useDefaultDir = NO;
        }
    }
    // Run the save panel to get the user's input
    savePanel = [NSSavePanel savePanel];
    [savePanel setTitle:NSLocalizedString(@"Save Data", @"Save Data on Save Panel")];
#if MAC_OS_X_VERSION_MIN_REQUIRED >= MAC_OS_VERSION_11_0
    savePanel.allowedContentTypes = [NSArray arrayWithObject:[UTType typeWithFilenameExtension:@"dat"]];
#else
    savePanel.allowedFileTypes = [LLStandardFileNames allowedFileTypes];
#endif
    if ([savePanel runModal] != NSModalResponseOK) {
        return NO;
    }
    
// Create the file

    fileURL = savePanel.URL;
    filePath = fileURL.path;
    if ([manager fileExistsAtPath:filePath]) {
        [manager removeItemAtPath:filePath error:NULL];
    }
    attr = @{NSFileHFSCreatorCode: [NSNumber numberWithUnsignedLong:LLDataFileCreator], 
                NSFileHFSTypeCode: [NSNumber numberWithUnsignedLong:LLDataFileType]};
    if (![[NSFileManager defaultManager] createFileAtPath:filePath contents:nil attributes:attr]) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDisplayPhysical" informativeText:
                            [NSString stringWithFormat:@"Unable to create file %@", filePath]];
        filePath = nil;
        return NO;
    }
    [[NSUserDefaults standardUserDefaults] setObject:filePath.pathComponents.lastObject 
                        forKey:LLLastFileNameKey];

    dataFileHandle = [NSFileHandle fileHandleForWritingAtPath:filePath];
    [dataFileHandle writeData:[self dataFileHeaderData]];
    
    [self clearEvents];                        // flush all the events in the buffer
    return YES;
}

// Clear all event definitions

- (BOOL)clearEventDefinitions;
{
    if (dataFileHandle != nil) {
        return NO;
    }
    [eventLock lock];
    [eventDict removeAllObjects];
    [eventsByCode removeAllObjects];
    data.length = 0;
    lastRead = data.length;
    dataDefinitions = NO;
    [eventLock unlock];
    return YES;
}

// Discard all the events in the buffer

- (void)clearEvents;
{
    [eventLock lock];
    data.length = 0;
    lastRead = data.length;
    [eventLock unlock];
}

- (void)closeDataFile;
{
    [dataFileHandle closeFile];
    filePath = nil;
    dataFileHandle = nil;
}

// Write the header that goes into every data file.  The headerString provides information about whether the binary
// data file was created in 32- or 64-bit mode.

- (NSData *)dataFileHeaderData;
{
    unsigned char stringLength;
    long index, events, dataBytes;
    LLDataEventDef *eventDef;
    NSString *headerString, *dateString;
    NSMutableData *headerData;

    headerData = [[NSMutableData alloc] init];
#ifdef __LP64__
    if (!dataDefinitions) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDoc.h" informativeText:
                        @"Data definitions are required in 64-bit mode" terminateAfter:YES];
    }
    headerString = [NSString stringWithFormat:@"\007\005006.3"];
#else
    headerString = [NSString stringWithFormat:@"\007\005006.%1d", (dataDefinitions) ? 2 : 0];
#endif
    [headerData appendBytes:[headerString cStringUsingEncoding:NSUTF8StringEncoding]
                    length:strlen([headerString cStringUsingEncoding:NSUTF8StringEncoding])];    // format specifier
    events = eventsByCode.count;
    [headerData appendBytes:&events length:sizeof(events)];                        // number of events defined

// Write the event descriptions.  Each description consists of its name in pascal string format, and
// the number of data bytes as a long int.  If there are data definitions, these are written
// immediately after these entries
 
    for (index = 0; index < events; index++)    {
        eventDef = eventsByCode[index];
        stringLength = [[eventDef name] lengthOfBytesUsingEncoding:NSUTF8StringEncoding];
        [headerData appendBytes:&stringLength length:sizeof(stringLength)];        // bytes in char name
        [headerData appendBytes:[[eventDef name] cStringUsingEncoding:NSUTF8StringEncoding] length:stringLength];    // name bytes
        dataBytes = [eventDef dataBytes];                                        // can be negative
        [headerData appendBytes:&dataBytes length:sizeof(dataBytes)];            // data bytes
        [headerData appendData:[eventDef dataDefinition]];
    }

// Write the date and time as strings
    
    dateString = [LLSystemUtil formattedDateString:[NSDate date] format:@"MMMM dd, yyyy"];
    stringLength = [dateString lengthOfBytesUsingEncoding:NSUTF8StringEncoding];
    [headerData appendBytes:&stringLength length:sizeof(stringLength)];            // number of bytes in char name
    [headerData appendBytes:[dateString cStringUsingEncoding:NSUTF8StringEncoding] length:stringLength];            // name bytes

    dateString = [LLSystemUtil formattedDateString:[NSDate date] format:@"HH:mm:ss"];
    stringLength = [dateString lengthOfBytesUsingEncoding:NSUTF8StringEncoding];
    [headerData appendBytes:&stringLength length:sizeof(stringLength)];            // number of bytes in char name
    [headerData appendBytes:[dateString cStringUsingEncoding:NSUTF8StringEncoding] length:stringLength];            // name bytes
    
    return headerData;
}

/*
Add event definitions.  Definitions are stored in an NSDictionary.  The NSString that
is the name of the event serves as its key.  The only two values that need to be recorded
are its code (event codes are integers that increase from 0), and the number of data bytes
(a value of -1 specifies an event with varying numbers of data bytes from instance to instance.
This variant accepts only events definitions that include data definitions.
*/

- (BOOL)defineEvents:(EventDefinition *)eventDefs count:(unsigned long)numEvents;
{
    short index;
    EventDefinition *pDef;
    NSString *eventName;
    LLDataEventDef *dataEventDef;
    const char *pChar;
   
    if (numEvents < 1) {
        return YES;
    }
    if (eventsByCode.count > 0 && !eventsHaveDataDefs) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDoc.h" informativeText:
                        @"Attempting to mix events with and without data definitions." terminateAfter:YES];
    }
    eventsHaveDataDefs = YES;
    [eventLock lock];
    for (index = 0; index < numEvents; index++) {
        pDef = &eventDefs[index];
        pChar = (char *)pDef->name;
        eventName = [[NSString alloc] initWithCString:pChar encoding:NSUTF8StringEncoding];
        if (eventDict[eventName] != nil) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDoc.h" informativeText:[NSString stringWithFormat:
                @"Attempt to define event \"%@\" more than once (ignored).", eventName]];
            continue;
        }
        pChar = (char *)pDef->definition.typeName;
        if (strcmp(pChar, "struct") == 0 && (pDef->definition.contents->typeName == 0)) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDoc.h" informativeText:[NSString stringWithFormat:
                    @"Attempt to define event \"%@\" with \"struct\" data that is nil (ignored)", eventName]];
            continue;
        }
        dataEventDef = [[LLDataEventDef alloc] initWithCode:eventsByCode.count
                name:eventName elementBytes:pDef->elementBytes dataDefinition:&pDef->definition];
        [eventsByCode addObject:dataEventDef];
        eventDict[eventName] = dataEventDef;
    }
    dataDefinitions = YES;
    [eventLock unlock];
    return YES;
}

// Return event definition associated with a given code

- (LLDataEventDef *)eventDefForCode:(long)eventCode;
{
    return eventsByCode[eventCode];
}

// Return event with a given name

- (LLDataEventDef *)eventNamed:(NSString *)eventName;
{
    return eventDict[eventName];
}

// Write one data event into the event buffer
- (void) eventToBuffer:(unsigned long)code dataPtr:(void *)pData bytes:(unsigned long)lengthBytes
                    writeLength:(BOOL)writeLength;
{
    unsigned long eventTimeMS;
    unsigned char charCode;
    unsigned short shortCode;
    unsigned long numEvents;
    NSMutableData *eventData;
    
    eventTimeMS = -startDate.timeIntervalSinceNow * 1000.0;
    eventData = [[NSMutableData alloc] init];

    // Start the event with the code for the event.  The number of bytes used depends
    // on the number of events defined.
    numEvents = eventDict.count;
    if (numEvents < 0x100) {                    // Bytes for the event code
        charCode = code;
        [eventData appendBytes:(void *)&charCode length:sizeof(charCode)];
    }
    else if (numEvents < 0x10000) {
        shortCode = code;
        [eventData appendBytes:(void *)&shortCode length:sizeof(shortCode)];
    }
    else {
        [eventData appendBytes:(void *)&code length:sizeof(code)];
    }

    // On variable length events, the length of the data must be inserted.
    // NB: The length might be zero, so we must write the length in all cases
    if (writeLength) {
        [eventData appendBytes:&lengthBytes length:sizeof(unsigned long)];
    }
    
    // If there are data, write the data.
    if (lengthBytes > 0) {
        [eventData appendBytes:pData length:lengthBytes];
    }
    [eventData appendBytes:(void *)&eventTimeMS length:sizeof(unsigned long)];

    // If the eventData is big, we use a separate thread to put it into the buffer.  Otherwise
    // insert it into the buffer(s) in line here.
    if (lengthBytes >= self.threadingThreshold) {
        [NSThread detachNewThreadSelector:@selector(threadedEventToBuffer:) toTarget:self withObject:eventData];
    }
    else {
        [eventLock lock];
        [data appendData:eventData];
        if (dataFileHandle != nil) {
            [dataFileHandle writeData:eventData];
        }
        [eventLock unlock];
    }
}

- (void)dispatchEvents;
{
    unsigned char charCode;
    unsigned short shortCode;
    unsigned long eventCode, numBytes, numEvents, obs, eTime;
    long dataBytes;
    NSData *eventData;
    NSNumber *eventTime;
    LLDataEventDef *eventDef;
    id anObserver;
    SEL methodSelector;
    IMP imp;

    // Initialize and get the start time for this schedule
    @autoreleasepool {
        for (; data != nil; ) {
            [eventLock lock];                                            // Lock before check starts
            if (lastRead < data.length) {                                // undispatched events?

    // get the event code from the buffer

                numEvents = eventDict.count;                            // get event code
                if (numEvents < 0x100) {
                    [self getEventBytes:(void *)&charCode length:sizeof(charCode)];
                    eventCode = charCode;
                }
                else  if (numEvents < 0x10000) {
                    [self getEventBytes:(void *)&shortCode length:sizeof(shortCode)];
                    eventCode = shortCode;
                }
                else {
                    [self getEventBytes:(void *)&eventCode length:sizeof(eventCode)];
                }

    // use the code to get the description of the event (name, number of bytes)

                eventDef = eventsByCode[eventCode];
                if ([eventDef code] != eventCode) {
                    [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDoc.h" informativeText:
                        [NSString stringWithFormat:@"dispatchEvents: Event \"%@\" code mismatch (%ld v. %ld).",
                        [eventDef name], [eventDef code], eventCode] terminateAfter:YES];
                }

    // get the event has data, read it from the buffer

                dataBytes = [eventDef dataBytes];
                if (dataBytes == 0) {
                   eventData = nil;
                }
                else {
                    if (dataBytes > 0) {
                        numBytes = dataBytes;                            // fixed length data, get length
                    }
                    else {                                               // negative means length data, get length
                        [self getEventBytes:(void *)&numBytes length:sizeof(unsigned long)];
                    }
                    eventData = [data subdataWithRange:NSMakeRange(lastRead, numBytes)];
                    lastRead += numBytes;
                }

                // Get the event time
                [self getEventBytes:&eTime length:sizeof(unsigned long)];
                eventTime = @(eTime);
                [eventLock unlock];                                        // Free lock while we dispatch data bytes

                // Dispatch the event to all observers that accept it.  ARC is bothered by performSelector, because
                // it doesn't know what the SEL is or how it might leak memory.  By defining the function for the
                // call, ARC can keep track.

                methodSelector = NSSelectorFromString([NSString stringWithFormat:@"%@:eventTime:", [eventDef name]]);
                [observerLock lock];
                for (obs = 0; obs < observerArray.count; obs++) {
                    anObserver = observerArray[obs];
                    if ([anObserver respondsToSelector:methodSelector]) {
                        imp = [anObserver methodForSelector:methodSelector];
                        void (*func)(id, SEL, NSData *, NSNumber *) = (void *)imp;
                        dispatch_async(dispatch_get_main_queue(), ^{
                            func(anObserver, methodSelector, eventData, eventTime);
                        });
                    }
                }
                [observerLock unlock];
            }
            else {                                                  // no events unread, sleep
                if (!retainEvents) {                                // if we're not retaining events, clear the buffer
                    data.length = 0;                                // not safe to use clearEvents, because events
                    lastRead = data.length;                         // might get posted between the unlock and lock.
                }
                [eventLock unlock];
                [NSThread sleepUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.025]];
            }
        }
    }
}

- (NSString *)filePath;
{
    return filePath;
}

// Check all views in an NSView hiearchy for those that respond to a particular selector.
// This is used to find the NSViews in a window that are will accept data events (using
// @selector(acceptsDataEvents)).  This function calls itself recursively to go down
// all the branches of the view hierarchy.

- (NSArray *)findViews:(NSView *)view respondingToSelector:(SEL)selector {

    long v;
    NSArray *returnArray;
    NSMutableArray *responders = nil;
    
    responders = [[NSMutableArray alloc] init];
    if ([view respondsToSelector:selector]) {
        [responders addObject:view];
    }
    if (view.subviews != nil) {
        for (v = 0; v < view.subviews.count; v++) {
            returnArray = [self findViews:view.subviews[v] respondingToSelector:selector];
            if (returnArray != nil) {
                [responders addObjectsFromArray:returnArray];
            }
        }
    }
    returnArray = (responders.count > 0) ? [NSArray arrayWithArray:responders] : nil;
    return returnArray;
}

// Read bytes from the event data buffer.  This method assumes that the eventLock has already been set

- (void) getEventBytes:(void *)pData length:(unsigned long)numBytes;
{
    [data getBytes:pData range:NSMakeRange(lastRead, numBytes)];
    lastRead += numBytes;
}

- (instancetype)init;
{
    if ((self = [super init])) {
        data = [[NSMutableData alloc] initWithCapacity:kLLInitialBufferSize];
        lastRead = data.length;
        eventDict = [[NSMutableDictionary alloc] init];
        eventsByCode = [[NSMutableArray alloc] init];
        eventLock = [[NSLock alloc] init];
        observerLock = [[NSLock alloc] init];
        observerArray = [[NSMutableArray alloc] init];
        useDefaultDir = YES;
        retainEvents = NO;                          // flush event buffer whenever possible
        _threadingThreshold = kDefaultThreadingThreshold;
        startDate = [NSDate date];
        [NSThread detachNewThreadSelector:@selector(dispatchEvents) toTarget:self withObject:nil];
    }
    return self;
}

- (long)numEvents;
{
    return eventDict.count;
}

- (long)putTimestamps:(NSData *)theData channel:(long)channel;
{
    TimestampData sData;
    long lastTime = -1;

    if (theData != nil) {
        sData.channel = channel;
        short *sPtr = (short *)theData.bytes;
        for (long index = 0; index < theData.length / sizeof(short); index++) {
            sData.time = lastTime = *sPtr++;
            [self putEvent:@"timestamp" withData:(Ptr)&sData];
        }
    }
    return lastTime;
}

- (void)putEvent:(NSString *)eventKey;
{
    LLDataEventDef *eventDef;

// Extract the event from the event dictionary

    if ((eventDef = eventDict[eventKey]) == nil) {
        if (!warned) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDoc.h" informativeText:
                [NSString stringWithFormat:@"putEvent: Attempt to putEvent for \"%@\", which has not been defined (future attempts will be ignored).",
                 eventKey]];
            warned = YES;
        }
        return;
    }
    if ([eventDef dataBytes] != 0) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDoc.h" informativeText:
            [NSString stringWithFormat:@"putEvent: Event \"%@\" is defined to have data.", eventKey]];
        return;
    }
    [self eventToBuffer:[eventDef code] dataPtr:(char *)NULL bytes:0 writeLength:NO];
}

- (void)putEvent:(NSString *)eventKey withData:(void *)pData;
{
    LLDataEventDef *eventDef;
    long dataBytes;

    // If we're called with no events defined, it's usually because someone is shutting down a plugin in the wrong order
    // Don't try to alert users: they can't fix it, the alert often causes a crash and it's all pretty harmless

    if (eventDict.count == 0) {
        return;
    }

// Extract the event from the event dictionary

    if ((eventDef = eventDict[eventKey]) == nil) {
        if (!warned) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDoc.h" informativeText:[NSString stringWithFormat:
                 @"putEvent: Attempt to putEvent for \"%@\", which has not been defined (no further warning will be issued).",
                 eventKey]];
            warned = YES;
        }
        return;
    }
    dataBytes = [eventDef dataBytes];
    if (dataBytes <= 0) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDoc.h" informativeText:
            [NSString stringWithFormat:
             @"putEvent: Event \"%@\" is defined as variable length and needs a length argument.", eventKey]];
        return;
    }
    [self eventToBuffer:[eventDef code] dataPtr:(char *)pData bytes:dataBytes writeLength:NO];
}

- (void)putEvent:(NSString *)eventKey withData:(char *)pData count:(long)count {

    LLDataEventDef *eventDef;
    
    if (count <= 0) {
        return;
    }
    
// Extract the event from the event dictionary

    if ((eventDef = eventDict[eventKey]) == nil) {
        return;
    }
    if ([eventDef dataBytes] > 0) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className
            informativeText:[NSString stringWithFormat:
            @"putEvent: Event \"%@\" is defined to have data of fixed length and takes no count argument.", eventKey]];
        return;
    }
    [self eventToBuffer:[eventDef code] dataPtr:(char *)pData bytes:(count * [eventDef elementBytes]) writeLength:YES];
}

- (void)putEvent:(NSString *)eventKey withData:(char *)pData lengthBytes:(long)length;
{
    LLDataEventDef *eventDef;
    
    if (length <= 0) {
        return;
    }

// Extract the event from the event dictionary

    if ((eventDef = eventDict[eventKey]) == nil) {
        if (!warned) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:[NSString stringWithFormat:
                @"putEvent: Attempt to putEvent for \"%@\", which has not been defined (no further warning will be issued)", eventKey]];
            warned = YES;
            return;
        }
    }
    if ([eventDef dataBytes] > 0) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className
            informativeText:[NSString stringWithFormat:
            @"putEvent: Event \"%@\" is defined to have data of fixed length and takes no length argument.", eventKey]];
        return;
    }
    [self eventToBuffer:[eventDef code] dataPtr:(char *)pData bytes:length writeLength:YES];
}

- (void) removeObserver:(id)anObserver;
{
    [observerLock lock];
    [observerArray removeObject:anObserver];
    [observerLock unlock];
}

- (void)setRetainEvents:(BOOL)state;
{
    retainEvents = state;
}

- (void)setUseDefaultDataDirectory:(BOOL)state;
{
    useDefaultDir = state;
}

// Very large events take a long time to compose and send to the data event buffer.  We thread them out so
// that data collection and display don't get locked out while the event is posted. 

- (void)threadedEventToBuffer:(NSData *)eventData;
{
    @autoreleasepool {
        [eventLock lock];
        [data appendData:eventData];
        if (dataFileHandle != nil) {
            [dataFileHandle writeData:eventData];
        }
        [eventLock unlock];
    }
}

@end
