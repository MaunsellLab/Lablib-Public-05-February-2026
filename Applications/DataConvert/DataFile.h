//
// DataFile.h
// DataConvert
//
// Copyright 2002-2026. All rights reserved.
//

@import AppKit;
#import <Lablib/LLDataFileReader.h>

extern NSString *LLDataType;
extern NSString *LLMatlabType;
extern NSString *LLMatlabText;

@interface DataFile : NSDocument {

    IBOutlet id             defView;
    IBOutlet NSButton       *disableButton;
    IBOutlet NSButton       *enableButton;
    IBOutlet id             eventView;
    IBOutlet id             hexView;
    IBOutlet id             infoView;
    IBOutlet NSView         *printSelectPanel;
    
    NSSize                  charSize;
    NSString                *dataFileName;
    long                    dataIndex;
    LLDataFileReader        *dataReader;
    int                     eventCountTextCols;
    int                     eventDataTextCols;
    int                     eventIndexTextCols;
    NSData                  *fileData;
    unsigned long           fileLength;
    NSFileWrapper           *fileWrap;
    long                    firstDataEventIndex;            // file index for first data event
    NSMutableDictionary     *fontDefaultAttributes;
    int                     hexAddressTextCols;
    unsigned long           hexTextLines;
    float                   lineDescenderPix;
    int                     maxEventDataBytes;
    int                     maxEventNameLength;
    unsigned int            printMode;
    short                   sampleIntervalMS;
    long                    selectedEventLine;
    long                    selectedEventCode;
    long                    selectedBytesStart;
    long                    selectedBytesStop;
}

@property (readonly, copy) NSString *dataFileName;
@property (readonly, copy) NSMutableAttributedString *infoString;
@property (readonly) float lineDescenderPix;
@property (readonly) float lineHeightPix;

- (BOOL)dataBytes:(Ptr)buffer length:(long)numBytes;
- (NSAttributedString *)definitionString:(long)line;
- (void)eventSelectionChanged:(long )newSelectionLine clickCount:(short)clicks;
- (NSAttributedString *)eventString:(long)line;
- (void)hexSelectionChanged:(long)newSelectionLine xPix:(short)x clickCount:(short)clicks;
- (NSAttributedString *)hexString:(long)line;
- (IBAction)printSelectType:(id)sender;
- (NSString *)printString:(long)line;
- (BOOL)readFromData:(NSData *)data ofType:(NSString *)typeName error:(NSError **)outError;
- (void)setEnabledEvents:(BOOL *)array;

@end
