//
// DRFMapStimTable.h
// DotsRFMap
//
// Copyright 2007-2026. All rights reserved.
//

#import "DRF.h"
#define kDefaultMaxMapValues    8
#define kMaxAziValues           kDefaultMaxMapValues
#define kMaxEleValues           kDefaultMaxMapValues
#define kMaxDirValues           12
#define kMaxSpeedValues         kDefaultMaxMapValues
#define kMaxRadiusValues        kDefaultMaxMapValues

@interface DRFMapStimTable : NSObject
{
    BOOL doneList[kMaxAziValues][kMaxEleValues][kMaxDirValues][kMaxSpeedValues][kMaxRadiusValues];
    BOOL localList[kMaxAziValues][kMaxEleValues][kMaxDirValues][kMaxSpeedValues][kMaxRadiusValues];
}

@property (readonly) MappingBlockStatus blockStatus;
@property (readonly) MapSettings mapSettings;

- (void)dumpStimList:(NSMutableArray *)list;
- (float)linearValueWithIndex:(long)index count:(long)count min:(float)min max:(float)max;
- (float)logValueWithIndex:(long)index count:(long)count min:(float)min max:(float)max;
- (void)makeDotsList:(NSMutableArray *)dotsList descList:(NSMutableArray *)descList;
- (void)newBlock;
- (void)reset;
- (void)tallyStimList:(NSMutableArray *)list count:(long)count;
- (void)updateBlockStatus;

@end
