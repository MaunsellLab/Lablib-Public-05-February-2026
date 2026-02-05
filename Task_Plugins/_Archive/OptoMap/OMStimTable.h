//
// OMStimTable.h
// OptoMap
//
// Copyright 2007-2025. All rights reserved.
//

#define kDefaultMaxMapValues    kMaxStimuli

@interface OMStimTable : NSObject
{
}

- (void)reset;
- (BOOL)selectTrial;
- (void)tallyStim;
- (void)updateBlockStatus;

@end
