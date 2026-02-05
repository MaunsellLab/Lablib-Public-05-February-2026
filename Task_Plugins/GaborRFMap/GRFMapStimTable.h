//
// GRFMapStimTable.h
// GaborRFMap
//
// Copyright 2007-2026. All rights reserved.
//

#import "GRF.h"
#define kDefaultMaxMapValues    8
#define kMaxAziValues           kDefaultMaxMapValues
#define kMaxEleValues           kDefaultMaxMapValues
#define kMaxSigValues           kDefaultMaxMapValues
#define kMaxSFValues            kDefaultMaxMapValues
#define kMaxDirValues           12
#define kMaxConValues           kDefaultMaxMapValues
#define kMaxTFValues            kDefaultMaxMapValues

@interface GRFMapStimTable : NSObject
{
    BOOL doneList[kMaxAziValues][kMaxEleValues][kMaxSigValues][kMaxSFValues][kMaxDirValues][kMaxConValues][kMaxTFValues];
    BOOL localList[kMaxAziValues][kMaxEleValues][kMaxSigValues][kMaxSFValues][kMaxDirValues][kMaxConValues][kMaxTFValues];
    long mapIndex;                  // index to instance of GRFMapStimTable
    long stimRemainingInBlock;
    NSMutableArray *currentStimList;
}

@property (readonly) long blockLimit;
@property (readonly) long blocksDone;
@property (readonly) MappingBlockStatus mappingBlockStatus;
@property (readonly) MapSettings mapSettings;
@property (readonly) long stimInBlock;

- (void)dumpStimList:(NSMutableArray *)list;
- (float)contrastValueFromIndex:(long)index count:(long)count min:(float)min max:(float)max;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithIndex:(long)index;
- (float)linearValueWithIndex:(long)index count:(long)count min:(float)min max:(float)max;
- (float)logValueWithIndex:(long)index count:(long)count min:(float)min max:(float)max;
- (void)makeMapStimList:(NSMutableArray *)list lastFrame:(long)lastFrame;
- (void)newBlock;
- (void)reset;
- (void)tallyStimList:(NSMutableArray *)list count:(long)count;
- (long)tallyStimList:(NSMutableArray *)list upToFrame:(long)frameLimit;
- (void)updateBlockParameters;

@end
