//
// LLDataFileReader.h
// Lablib
//
// Copyright 2017-2026. All rights reserved.
//

#import <Lablib/LLDataDoc.h>
#import <Lablib/LLDataEventDef.h>

#define kADChannels            8

@interface LLDataFileReader : NSObject <LLDataReader> {

    BOOL                allocated;
    NSMutableDictionary *bundledEvents;
    unsigned long       *cumulativeEnabledEvents;        // cumulative count of enabled events by trial
    unsigned long       currentEventIndex;
    BOOL                dataDefinitions;
    long                dataIndex;
    float               dataFormat;
    BOOL                *enabledEvents;
    unsigned long       *eventCounts;                    // total count of each type of event
    NSMutableArray      *cumulativeEvents;                // count of each type of event for each trial
    NSMutableArray      *eventDesc;
    NSMutableArray      *eventsByCode;
    NSMutableDictionary *eventsDict;
    NSString            *fileCreateDate;
    NSString            *fileCreateTime;
    NSData              *fileData;
    NSDate              *fileDate;
    NSString            *fileName;
    long                fileStartTime;
    long                firstDataEventIndex;
    long                lastIndex;
    long                lastLineRead;
    long                lastSampleTime[kADChannels];
    unsigned long       lineCounter;
    unsigned long       maxEventCount;
    unsigned long       maxEventDataBytes;
    unsigned long       maxEventNameLength;
    unsigned long       maxTrials;
    long                nextIndex;
    long                numEvents;
    long                sampleIntervalMS;
    long                spikeStartTime;
    BOOL                *timedEvents;
    unsigned long       trialCount;
    NSMutableArray      *trialStartIndices;
    long                trialStartTime;
}

@property (readonly) BOOL dataDefinitions;
@property (readonly) float dataFormat;
@property unsigned long dataIndex;
@property (readonly, copy) NSString *dataString;
@property (readonly) unsigned long enabledEventsInFile;
@property (readonly) unsigned long *eventCounts;
@property (readonly, copy) NSData *eventsAsMatlabStrings;
@property (readonly) long fileBytes;
@property (readonly, copy) NSString *fileCreateDate;
@property (readonly, copy) NSString *fileCreateTime;
@property (readonly, copy) NSDate *fileDate;
@property (readonly) unsigned long firstDataEventIndex;
@property (readonly) long length;
@property (readonly) unsigned long maxEventCount;
@property (readonly) unsigned long maxEventDataBytes;
@property (readonly) unsigned long maxEventNameLength;
@property (readonly) long numEvents;                                // return the number of event definitions
@property (readonly) LLDataEvent *readEvent;
@property (readonly) unsigned long readEventCode;

- (void)appendMatlabString:(NSString *)eventString toData:(NSMutableData *)data;
- (NSString *)arrayAsMatlabString:(NSArray *)array lValueString:(NSString *)lValueString;
- (long)bytesInDataEvent:(LLDataEvent *)pEvent;
- (void)countEvents;
- (BOOL)dataBytes:(Ptr)buffer length:(long)numBytes;
- (BOOL)dataBytes:(Ptr)buffer range:(NSRange)range;
- (void)dataDeviceMixError;
- (LLDataEventDef *)dataEventDefWithIndex:(long)index;
- (unsigned long)eventCodeForEventName:(NSString *)name;
- (NSArray *)eventDataAsStrings:(LLDataEvent *)pEvent prefix:(NSString *)prefix
                    suffix:(NSString *)suffix;
- (NSString *)eventTimeAsString:(LLDataEvent *)pEvent prefix:(NSString *)prefix
            suffix:(NSString *)suffix;
- (NSData *)fileData;
- (LLDataEvent *)findEventByIndex:(unsigned long)index line:(long *)pLine;
- (LLDataEvent *)findEventByLine:(unsigned long)line index:(long *)pIndex;
- (instancetype)initWithData:(NSData *)data;
- (BOOL)readFromData:(NSData *)data ofType:(NSString *)typeName error:(NSError **)outError;
- (BOOL)readFromURL:(NSURL *)absoluteURL ofType:(NSString *)typeName error:(NSError **)outError;
- (void)rewind;
- (void)setEnabledEvents:(BOOL *)enabledArray;
- (BOOL)setFileData:(NSData *)data;
- (void)writeBuffersToMatlab:(NSMutableData *)data prefix:(NSString *)prefix;

@end
