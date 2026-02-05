//
// TRMapStimTable.h
// Transect
//
// Copyright 2021-2026. All rights reserved.
//

#import "TR.h"
#define kDefaultMaxMapValues    8
#define kMaxAziValues           kDefaultMaxMapValues
#define kMaxEleValues           kDefaultMaxMapValues
#define kMaxContValues          kDefaultMaxMapValues
#define kMaxPowerValues         kDefaultMaxMapValues

@interface TRMapStimTable : NSObject
{
    BOOL doneList[kMaxAziValues][kMaxEleValues][kMaxContValues][kMaxPowerValues];
    BOOL localList[kMaxAziValues][kMaxEleValues][kMaxContValues][kMaxPowerValues];
}

@property (readonly) long blockLimit;
@property (readonly) long blocksDone;
@property (readonly) TRBlockStatus blockStatus;
@property stimRemainingInBlock;
@property (readonly) StimSetting stimSettings;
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
