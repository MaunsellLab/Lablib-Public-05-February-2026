//
//  LLDataDoc.h
//  Lablib
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright 2003-2023. All rights reserved.
//

@import AppKit;
#import <Lablib/LLDataEventDef.h>

#define    kLLAutoreleaseIntervalS        10
#define    kLLInitialBufferSize        1000000
#define    LLDataFileCreator            'LLdi'
#define    LLDataFileType                'DAT6'

@interface LLDataDoc : NSDocument {
    NSMutableData         *data;                    // pointer to NSData (actual event buffer)
    BOOL                dataDefinitions;
    NSFileHandle         *dataFileHandle;        // handle for writing data to a file
    NSMutableDictionary    *eventDict;                // Dictionary for event info indexed by name (putEvent)
    NSLock                *eventLock;
    NSMutableArray        *eventsByCode;            // Array for event info indexed by event code (getEvent)
    BOOL                eventsHaveDataDefs;        // indicated whether event definitions have data defintions
    NSString            *filePath;
    unsigned long         lastRead;                // offset to next byte to write
    NSMutableArray        *observerArray;
    NSLock                *observerLock;
    BOOL                retainEvents;            // don't flush events after dispatch
    AbsoluteTime        startTime;
    NSDate              *startDate;
//    unsigned long       threadingThreshold;
    BOOL                useDefaultDir;
}

@property (readonly) BOOL clearEventDefinitions;
@property (readonly) BOOL createDataFile;
@property (readonly, retain) NSData *dataFileHeaderData;
@property (readonly, copy) NSString *fileName;
@property (readonly, copy) NSString *filePath;
@property (readonly) long numEvents;
@property unsigned long threadingThreshold;

- (void)addObserver:(id)anObserver;
- (void)clearEvents;
- (void)closeDataFile;
- (BOOL)defineEvents:(EventDefinition *)eventDefs count:(unsigned long)numEvents;
- (void)dispatchEvents;
- (LLDataEventDef *)eventNamed:(NSString *)eventName;
- (LLDataEventDef *)eventDefForCode:(long)eventCode;
- (void)eventToBuffer:(unsigned long)code dataPtr:(void *)pData bytes:(unsigned long)lengthBytes
                    writeLength:(BOOL)writeLength;
- (NSArray *)findViews:(NSView *)view respondingToSelector:(SEL)selector;
- (void)getEventBytes:(void *)pData length:(unsigned long)numBytes;
- (void)putEvent:(NSString *)eventKey;
- (void)putEvent:(NSString *)eventKey withData:(void *)pDdata;
- (void)putEvent:(NSString *)eventKey withData:(char *)pData lengthBytes:(long)length;
- (void)putEvent:(NSString *)eventKey withData:(char *)pData count:(long)count;
- (long)putTimestamps:(NSData *)theData channel:(long)channel;
- (void)removeObserver:(id)anObserver;
- (void)setRetainEvents:(BOOL)state;
//- (void)setThreadingThreshold:(unsigned long)threshold;
- (void)setUseDefaultDataDirectory:(BOOL)state;

@end
