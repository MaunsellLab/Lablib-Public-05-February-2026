//
// LLNE500Pump
// Lablib
//
// Copyright 2017-2026 All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLNE500Pump : NSWindowController<NSStreamDelegate> {

    IBOutlet NSTextView     *consoleView;
    NSDictionary            *errorDict;
    IBOutlet NSTextField    *hostTextField;
    BOOL                    notCommunicating;
    IBOutlet NSTextField    *portTextField;
    float                   previousUL;
    IBOutlet NSTextField    *rigIDTextField;
    NSArray                 *topLevelObjects;
    NSDictionary            *statusDict;
    NSInputStream           *streamIn;
    NSOutputStream          *streamOut;
    NSLock                  *streamsLock;
}

@property BOOL exists;
@property BOOL purgeMode;

- (void)closeStreams;
- (void)doMicroliters:(float)microliters;
- (void)postExchange:(NSString *)message reply:(uint8_t *)pBuffer length:(NSInteger)length;
- (void)postInfo:(NSString *)str textColor:(NSColor *)theColor;
- (BOOL)writeMessage:(NSString *)message;

@end
