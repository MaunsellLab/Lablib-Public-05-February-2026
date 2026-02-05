//
// LLSockets.h
// Lablib
//
// Copyright 2016-2026 All rights reserved.
//
//

#import <AppKit/AppKit.h>

#define kReadBufferSize     (NSUInteger)1024
#define kLLUseSocketKey     @"LLUseSocket"

@interface LLSockets : NSWindowController<NSStreamDelegate> {

    long                    bytesRead;
    IBOutlet NSTextView     *consoleView;
    NSDictionary            *deviceNameDict;
    IBOutlet NSTextField    *hostTextField;
    NSInputStream           *inputStream;
    BOOL                    inputStreamOpen;
    NSOutputStream          *outputStream;
    BOOL                    outputSpaceAvailable;
    BOOL                    outputStreamOpen;
    IBOutlet NSTextField    *portTextField;
    uint8_t                 readBuffer[kReadBufferSize];
    NSMutableDictionary     *responseDict;
    IBOutlet NSTextField    *rigIDTextField;
    NSArray                 *topLevelObjects;
    NSLock                  *streamsLock;
}

@property (readonly, copy) NSString *rigID;
@property (nonatomic) double timeoutS;

- (void)closeStreams;
- (void)postToConsole:(NSString *)str textColor:(NSColor *)textColor;
- (NSMutableDictionary *)writeDictionary:(NSMutableDictionary *)dict;
- (NSMutableDictionary *)writeDictionary:(NSMutableDictionary *)dict silent:(BOOL)doPosting;

@end
