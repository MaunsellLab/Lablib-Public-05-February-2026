//
// LLSockets.m
// Lablib
//
// Copyright 2016-2026 All rights reserved.
//

#import <Lablib/LLSystemUtil.h>

#define kLLSocketsHostKey           @"LLSocketsHost"
#define kLLSocketNumStatusStrings   9
#define kLLSocketsPortKey           @"LLSocketsPort"
#define kLLSocketsRigIDKey          @"LLSocketsRigID"
#define kLLSocketsMinTimeoutS       0.200
#define kLLSocketsVerboseKey        @"LLSocketsVerbose"
#define kLLSocketsWindowVisibleKey  @"kLLSocketsWindowVisible"

#define kDelayMSPerByte             (1.0 / 25000)
#define kMinTimeoutS                0.200

enum {kReceiveJSON = 1, kStop};
enum {kShowErrors, kShowInfo, kShowAll};

#import <Lablib/LLSockets.h>

NSString *statusStrings[kLLSocketNumStatusStrings] = {
    @"NSStreamStatusNotOpen",
    @"NSStreamStatusOpening",
    @"NSStreamStatusOpen",
    @"NSStreamStatusReading",
    @"NSStreamStatusWriting",
    @"NSStreamStatusAtEnd",
    @"NSStreamStatusClosed",
    @"NSStreamStatusError",
    @"Unknown status code"
};

@interface LLSockets()

@property BOOL      responseReceived;
@property long      serialNumber;
@property BOOL      windowVisible;
@property NSLock    *writeDictLock;

@end

@implementation LLSockets

+ (NSThread *)networkThread;
{
    static NSThread *networkThread = nil;
    static dispatch_once_t oncePredicate;

    dispatch_once(&oncePredicate, ^{
        networkThread = [[NSThread alloc] initWithTarget:self selector:@selector(networkThreadMain:) object:nil];
        [networkThread start];
    });
    return networkThread;
}

+ (void)networkThreadMain:(id)unused;
{
    do {
        @autoreleasepool {
            [[NSRunLoop currentRunLoop] run];
        }
    } while (YES);
}

- (void)closeStreams;
{
    [streamsLock lock];
    [inputStream close];
    [outputStream close];
    [self performSelector:@selector(removeFromCurrentThread:) onThread:[[self class] networkThread]
               withObject:inputStream waitUntilDone:YES];
    [self performSelector:@selector(removeFromCurrentThread:) onThread:[[self class] networkThread]
               withObject:outputStream waitUntilDone:YES];
    inputStream = nil;
    outputStream = nil;
    [streamsLock unlock];
}

- (void)dealloc;
{
    [streamsLock lock];
    [[NSUserDefaults standardUserDefaults] setBool:self.windowVisible forKey:kLLSocketsWindowVisibleKey];
}

- (instancetype)init;
{
    if ((self = [super init]) == nil) {
        return nil;
    }
    NSMutableDictionary *defaultSettings = [[NSMutableDictionary alloc] init];
    defaultSettings[kLLSocketsHostKey] = @"http://127.0.0.1";
    defaultSettings[kLLSocketsRigIDKey] = @"rig0";
    defaultSettings[kLLSocketsPortKey] = @9990;
    defaultSettings[kLLSocketsVerboseKey] = [NSNumber numberWithInteger:kShowErrors];
    [[NSUserDefaults standardUserDefaults] registerDefaults:defaultSettings];
    _timeoutS = kLLSocketsMinTimeoutS;
    deviceNameDict = @{@"rig 1": @"Rig_1",
                @"rig 2": @"Rig_2",
                @"rig 3": @"Rig_3",
                @"rig 4": @"Rig_4",
                @"rig2p": @"LEDdaq",
                @"rig 2p": @"LEDdaq"};

    streamsLock = [[NSLock alloc] init];
    _writeDictLock = [[NSLock alloc] init];

    if (self.window == nil) {
        NSArray *theArray;
        [[NSBundle bundleForClass:[self class]] loadNibNamed:@"LLSockets" owner:self topLevelObjects:&theArray];
        topLevelObjects = theArray;
        [self window];
        /*
        if (self.window.screen != [NSScreen mainScreen]) {
            NSPoint origin = [NSScreen mainScreen].frame.origin;
            [self.window setFrameOrigin:NSMakePoint(origin.x + 100, origin.y + 100)];
        }
        */
        if ([[NSUserDefaults standardUserDefaults] boolForKey:kLLSocketsWindowVisibleKey] || YES) {
            [self showWindow:self];
            [self.window makeKeyAndOrderFront:self];
        }
    }
    [self postToConsole:@"LLSockets initialized\n" textColor:[NSColor blackColor]];
    return self;
}

- (void)openStreams;
{
    CFReadStreamRef readStream;
    CFWriteStreamRef writeStream;

    NSURL *url = [NSURL URLWithString:[[NSUserDefaults standardUserDefaults] stringForKey:kLLSocketsHostKey]];
    int port = (int)[[NSUserDefaults standardUserDefaults] integerForKey:kLLSocketsPortKey];
    
    [streamsLock lock];
    CFStreamCreatePairWithSocketToHost(kCFAllocatorDefault, (__bridge CFStringRef)url.host, port, &readStream, &writeStream);
    inputStream = (__bridge NSInputStream *)readStream;
    outputStream = (__bridge NSOutputStream *)writeStream;
    CFRelease(readStream);
    CFRelease(writeStream);
    inputStream.delegate = self;
    outputStream.delegate = self;
    [self performSelector:@selector(scheduleInCurrentThread:) onThread:[[self class] networkThread]
               withObject:inputStream waitUntilDone:YES];
    [self performSelector:@selector(scheduleInCurrentThread:) onThread:[[self class] networkThread]
               withObject:outputStream waitUntilDone:YES];
    inputStreamOpen = outputStreamOpen = outputSpaceAvailable = NO;
    [inputStream open];
    [outputStream open];
    [streamsLock unlock];
}

- (void)post:(NSAttributedString *)attrStr;
{
    [consoleView.textStorage appendAttributedString:attrStr];
    [consoleView scrollRangeToVisible:NSMakeRange(consoleView.textStorage.length, 0)];
}

- (void)postToConsole:(NSString *)str textColor:(NSColor *)theColor;
{
    NSAttributedString *attrStr;
    NSDictionary *attr = @{NSForegroundColorAttributeName: theColor};
    
    attrStr = [[NSAttributedString alloc] initWithString:str attributes:attr];
    [self performSelectorOnMainThread:@selector(post:) withObject:attrStr waitUntilDone:NO];
}

- (void)removeFromCurrentThread:(NSStream *)stream;
{
    [stream removeFromRunLoop:[NSRunLoop currentRunLoop] forMode:NSRunLoopCommonModes];
}

- (NSString *)rigID;
{
    return [[NSUserDefaults standardUserDefaults] stringForKey:kLLSocketsRigIDKey].lowercaseString;
}

- (void)scheduleInCurrentThread:(NSStream *)stream;
{
    [stream scheduleInRunLoop:[NSRunLoop currentRunLoop] forMode:NSRunLoopCommonModes];
}

/*
 Occasionally, for reasons I cannot work out, inputStream will get an NSStreamEventHasBytesAvailable event immediately
 after completing a buffer read.  I could see how an event might get created if the read were done piecemeal, with 
 the first incarnation draining all the bytes after event occurred, leaving the second event with nothing to read. 
 But when I measure things, the reads are essentially always occurring atomically.  For now it seems safe to ignore
 these apparently supurious events.
*/

- (void)stream:(NSStream *)stream handleEvent:(NSStreamEvent)eventCode;
{
    long index;
    NSInteger lengthBytes;
    NSMutableData *JSONData = nil;
    NSError *error;
    uint32_t bytesToRead = 0;
    uint8_t *pBytes = (uint8_t *)&bytesToRead;

    switch (eventCode) {
        case NSStreamEventHasBytesAvailable:
            if (stream == inputStream) {
                JSONData = [[NSMutableData alloc] init];
                while (inputStream.hasBytesAvailable) {
                    lengthBytes = [(NSInputStream *)stream read:readBuffer maxLength:kReadBufferSize];
                    if (lengthBytes > 0) {
                        index = 0;
                        while (bytesRead < 4) {
                            *pBytes++ = readBuffer[index++];
                            bytesRead++;
                            if (index >= lengthBytes) {
                                break;
                            }
                        }
                        if (index >= lengthBytes) {
                            continue;
                        }
                        if (bytesRead >= 4) {
                            [JSONData appendBytes:(const void *)&readBuffer[index] length:lengthBytes - index];
                            bytesRead += lengthBytes - index;
                        }
                    }
                    else if (lengthBytes < 0) {
                        if ((inputStream.streamError).code != 0) {
                            NSLog(@"LLSockets: error %ld reading data. %@", (inputStream.streamError).code,
                                      (inputStream.streamError).localizedDescription);
                        }
                    }
                    if (bytesRead == bytesToRead) {
                        responseDict = [NSJSONSerialization JSONObjectWithData:JSONData options:0 error:&error];
                        self.responseReceived = YES;
                        break;
                    }
                }
            }
            break;
        case NSStreamEventOpenCompleted:
            if (stream == inputStream) {
                inputStreamOpen = YES;
            }
            else if (stream == outputStream) {
                outputStreamOpen = YES;
            }
            break;
        case NSStreamEventHasSpaceAvailable:
            outputSpaceAvailable = YES;
            break;
        case NSStreamEventEndEncountered:
            break;
        case NSStreamEventErrorOccurred:
            NSLog(@"%@", [NSString stringWithFormat:@"LLSockets: NSStreamEventErrorOccurred: Status %lu Error %@",
                          (unsigned long)[stream streamStatus], [stream streamError]]);
            break;
        case NSStreamEventNone:
            NSLog(@"LLSockets: NSStreamEventNone");
            break;
    }
}

- (void)setTimeoutS:(double)newTimeoutS;
{
    _timeoutS = MAX(newTimeoutS, kMinTimeoutS);
}

// We can't access window or window.visible except on the main thread, so we need to track window.visible ourselves

-(void)showWindow:(id)sender
{
    [super showWindow:sender];
    self.windowVisible = YES;
}

- (void)windowWillClose:(NSNotification *)notification;
{
    if (notification.object == self.window) {
        self.windowVisible = NO;
    }
}

/*
 writeDictionary is the main function for communicating with the server.  I tried to set things up with the
 client and server maintaining a connection across multiple transmissions, but it always got in trouble.  The
 current approach opens and closes a connection for each dictionary transfer.
 
 We need to make the writing atomic, so we use a lock to prevent getting interrupted part way through the process.
 This is complicated by the fact that writeDictionary can call itself recursively if it fails to connect with the
 PC.  For this reason, the lock needs to be aware of the "retry" count.
*/

- (NSMutableDictionary *)writeDictionary:(NSMutableDictionary *)dict;
{
    return [self writeDictionary:dict silent:NO retry:0];
}

- (NSMutableDictionary *)writeDictionary:(NSMutableDictionary *)dict silent:(BOOL)noInfoPosting;
{
    return [self writeDictionary:dict silent:noInfoPosting retry:0];
}

- (NSMutableDictionary *)writeDictionary:(NSMutableDictionary *)dict silent:(BOOL)noInfoPosting retry:(long)retry;
{
    BOOL success;
    NSData *JSONData;
    NSString *deviceName, *rigID;
    uint32_t JSONLength, bufferLength;
    NSError *error;
    uint8_t *pBuffer;
    long totalWritten, writtenBytes;
    double startTime, beginTime, endTime, outOpenTime, thisTimeoutS;
    double writeTime;
    
    // LLSockets controls the GUI window with the Rig ID field, and is responsible for passing the Rig ID
    // to the PC.  It is added to every dictionary that is sent to the PC
    
    rigID = [self rigID];
    deviceName = deviceNameDict[rigID.lowercaseString];
    if (deviceName == nil) {
        [self postToConsole:[NSString stringWithFormat:@"%@ is an unknown rig ID\n", rigID]
                  textColor:[NSColor redColor]];
        return nil;
    }
    // We can be called recurrently, so only lock on initial entry.  During the initial entry, we set up the
    // deviceName and serial number, so these will remain the same throughout any re-tries
    if (retry == 0) {
        [self.writeDictLock lock];
        dict[@"deviceName"] = deviceName;
        _serialNumber++;                    // (zero serial number not allowed -- don't know why)
        dict[@"serialNum"] = [NSNumber numberWithLong:self.serialNumber];
    }
    [self openStreams];                     // create streams and ask them to open
    JSONData = [NSJSONSerialization dataWithJSONObject:dict options:0 error:&error];
    JSONLength = (uint32_t)JSONData.length;
    bufferLength = JSONLength + sizeof(uint32_t);
    pBuffer = (uint8_t *)malloc(bufferLength);
    *(uint32_t *)pBuffer = JSONLength;
    [JSONData getBytes:&pBuffer[sizeof(uint32_t)] length:JSONLength];
    
    // Wait for output channel to finish opening
    
    startTime = beginTime = [LLSystemUtil getTimeS];
    while (!outputStreamOpen) {
            if ([LLSystemUtil getTimeS] - startTime > kMinTimeoutS * (1 + 0.5 * retry)) {
            [self closeStreams];
            if (retry >= 2) {
                [self postToConsole:[NSString stringWithFormat:
                        @"Timed out waiting for open output stream (%.0f), retry %ld (%@)\n Giving up\n",
                        kMinTimeoutS * (1 + 0.5 * retry) * 1000.0, retry + 1, dict[@"command"]]
                        textColor:[NSColor redColor]];
                return nil;
            }
            if ((retry == 0) && !self.windowVisible) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.window makeKeyAndOrderFront:self];
                });
            }
            responseDict = [self writeDictionary:dict silent:noInfoPosting retry:retry + 1]; // try again a level deeper
            if (retry == 0) {                                                                // only level 0 unlocks
                [self.writeDictLock unlock];
            }
            return responseDict;
        }
    }
    outOpenTime = [LLSystemUtil getTimeS];
    self.responseReceived = NO;
    bytesRead = totalWritten = 0;
    while (totalWritten < bufferLength) {
        while (!outputSpaceAvailable) {};
        outputSpaceAvailable = NO;
        writtenBytes = [outputStream write:(pBuffer + totalWritten) maxLength:(bufferLength - totalWritten)];
        if (writtenBytes >= 0) {
            totalWritten += writtenBytes;
        }
        else {
            error = outputStream.streamError;
            [self postToConsole:[NSString stringWithFormat:@"Output stream error (%ld): %@\n",
                                 error.code, error.localizedDescription] textColor:[NSColor redColor]];
            if (!self.windowVisible) {
                [self.window makeKeyAndOrderFront:self];
            }
            [self closeStreams];
            if (retry == 0) {
                [self.writeDictLock unlock];
            }
            return nil;
        }
    }
    writeTime = [LLSystemUtil getTimeS];

    // Get the response from the PC
    
    thisTimeoutS = MAX(self.timeoutS, bufferLength * kDelayMSPerByte) * (1 + 0.5 * retry);
    startTime = [LLSystemUtil getTimeS];
    while (!self.responseReceived) {
        if ([LLSystemUtil getTimeS] - startTime > thisTimeoutS) {
            [self closeStreams];
            if (retry >= 2) {
                if (!self.windowVisible) {
                    [self.window makeKeyAndOrderFront:self];
                }
                [self postToConsole:
                    [NSString stringWithFormat:
                    @"Sent %d bytes, read %ld before timeout (%ld ms)\n Giving up after 3 retries\n",
                    JSONLength, bytesRead, (long)(thisTimeoutS * 1000.0)] textColor:[NSColor redColor]];
                return nil;
            }
            responseDict = [self writeDictionary:dict silent:noInfoPosting retry:retry + 1];
            if (retry == 0) {
                [self.writeDictLock unlock];
            }
            return responseDict;
        }
    }
    endTime = [LLSystemUtil getTimeS];
    long verbosity = [[NSUserDefaults standardUserDefaults] integerForKey:kLLSocketsVerboseKey];
    if (!noInfoPosting && verbosity > kShowErrors) {
        [self postToConsole:[NSString stringWithFormat:@"Sent %d bytes, received %ld bytes (%.0f/%.f ms) %@ %@\n",
                        JSONLength, bytesRead,
                        1000.0 * (outOpenTime - beginTime),
                        1000.0 * (endTime - writeTime), dict[@"command"],
                        retry > 0 ? @"(successful retry)" : @""]
                        textColor:(bytesRead > 0) ? [NSColor blackColor] : [NSColor redColor]];
    }
    success = [responseDict[@"success"] boolValue];
    if (!success) {
        if (responseDict[@"errorMessage"] != nil) {
            [self postToConsole:[NSString stringWithFormat:@"   Received: %@\n",
                                 responseDict[@"errorMessage"]] textColor:[NSColor redColor]];
        }
        else {
            [self postToConsole:
                    [NSString stringWithFormat:@"\"%@\" failed with no message\n", dict[@"command"]]
                    textColor:[NSColor redColor]];
        }
    }
    else if (!noInfoPosting && verbosity == kShowAll) {
        [self postToConsole:[NSString stringWithFormat:@"%@\n", dict] textColor:[NSColor blackColor]];
        [self postToConsole:@"   Received: success\n" textColor:[NSColor blackColor]];
    }
    [self closeStreams];
    if (retry == 0) {
        [self.writeDictLock unlock];
    }
    return responseDict;
}

@end
