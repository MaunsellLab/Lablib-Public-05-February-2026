//
//  VFMapStimTable.h
//  VFMap
//
//  Created by John Maunsell on 11/2/07.
//  Copyright 2007-2023. All rights reserved.
//

#import "VF.h"
#define kDefaultMaxMapValues    8
#define kMaxAziValues           kDefaultMaxMapValues
#define kMaxEleValues           kDefaultMaxMapValues
#define kMaxSigValues           kDefaultMaxMapValues
#define kMaxSFValues            kDefaultMaxMapValues
#define kMaxDirValues           12
#define kMaxConValues           kDefaultMaxMapValues
#define kMaxTFValues            kDefaultMaxMapValues

@interface VFMapStimTable : NSObject
{
    long blockLimit;
    BOOL doneList[kMaxAziValues][kMaxEleValues][kMaxSigValues][kMaxSFValues][kMaxDirValues][kMaxConValues][kMaxTFValues];
    BOOL localList[kMaxAziValues][kMaxEleValues][kMaxSigValues][kMaxSFValues][kMaxDirValues][kMaxConValues][kMaxTFValues];
    long mapIndex;                  // index to instance of VFMapStimTable
    int stimRemainingInBlock;
    int stimInBlock;
    NSMutableArray *currentStimList;
}

@property (readonly) long blocksDone;
@property (readonly) MappingBlockStatus mappingBlockStatus;
@property (readonly) MapSettings mapSettings;
@property (readonly) long stimInBlock;
@property (readonly) long stimDoneInBlock;

- (void)dumpStimList:(NSMutableArray *)list;
- (float)contrastValueFromIndex:(long)index count:(long)count min:(float)min max:(float)max;
- (instancetype)initWithIndex:(long)index;
- (float)linearValueWithIndex:(long)index count:(long)count min:(float)min max:(float)max;
- (float)logValueWithIndex:(long)index count:(long)count min:(float)min max:(float)max;
- (void)makeMapStimList:(NSMutableArray *)list lastFrame:(long)lastFrame;
- (void)newBlock;
- (void)reset;
- (void)tallyStimList:(NSMutableArray *)list  count:(long)count;
- (void)tallyStimList:(NSMutableArray *)list  upToFrame:(long)frameLimit;
- (void)updateBlockParameters;

@end
