//
//  LLDataEventDef.h
//  Lablib
//
//  Created by John Maunsell on 3/11/05.
//  Copyright 2005-2023. All rights reserved.
//

@import AppKit;
#import <Lablib/LLDataEvent.h>
#import <Lablib/LLDataReader.h>

typedef struct EventDataDef {
    char               *typeName;      // name of the type of data (long, short...)
    char               *dataName;      // name of the data entry
    long                elements;       // number of elements (for arrays)
    unsigned long       offsetBytes;    // bytes from the start of data
    unsigned long       elementBytes;   // number of bytes in an element
    struct EventDataDef *contents;      // additional contents (for structs)
    unsigned long       tags;           // number of tags (in a structure only)
} EventDataDef;

typedef struct {
    char *name;                 // string with name of event
    long elementBytes;          // bytes in each element of data
    EventDataDef definition;    // definition of the data content
} EventDefinition;

@interface LLDataEventDef : NSObject {

    unsigned long    arrayOffsetBytes;  // Offset indeterminate array after its header
    long            code;               // Code unique to this instance of a data event
    long            dataBytes;          // Number of data bytes stored (== elementBytes for non-arrays)
    NSMutableArray  *dataDefs;          // Definitions for the data stored
    long            defIndex;           // Index for the next definition to read
    long            elementBytes;       // Number of bytes in each element (for arrays)
    BOOL            isStringData;       // Flag for a data definition that is a string
    NSString        *name;              // Name of this data event
    unsigned long    nestLevel;         // Nest level (used during parsing)
    unsigned long    offsetBytes;       // Offset bytes within structs
    unsigned long    tags;              // Number of tags within structs
}

@property (readonly) long code;
- (unsigned long)countStructTags:(EventDataDef *)pDef;
@property (readonly) long dataBytes;
@property (readonly, retain) NSData *dataDefinition;
- (long)entryBytes:(EventDataDef *)pDef;
@property (readonly) long elementBytes;
- (NSArray *)eventDataAsStrings:(LLDataEvent *)pEvent prefix:(NSString *)prefix suffix:(NSString *)suffix;
- (NSString *)eventDataElementsAsString:(LLDataEvent *)pEvent;
- (NSArray *)eventEntryAsStrings:(Ptr)dataPtr length:(long)length prefix:(NSString *)prefix suffix:(NSString *)suffix;
- (instancetype)initWithCode:(long)initCode name:(NSString *)initName dataBytes:(long)initBytes;
- (instancetype)initWithCode:(long)initCode name:(NSString *)initName elementBytes:(long)eleBytes
                                    dataDefinition:(EventDataDef *)pDataDef;
@property (getter=isStringData, readonly) BOOL stringData;
@property (readonly, copy) NSString *name;
- (unsigned long)padBytes:(unsigned long)sizeBytes offset:(unsigned long)offsetBytes;
- (BOOL)parseDefinition:(EventDataDef *)pDef;
- (void)readDefinitionsFromFile:(id<LLDataReader>)dataFileReader;
- (long)simpleTypeIndex:(EventDataDef *)pDef;
- (NSString *)stringForType:(long)dataType buffer:(Ptr)dataPtr index:(long)index;

@end
