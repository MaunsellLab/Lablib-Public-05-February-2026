//
// ABUtilities.h
// Blink
//
// Copyright 2023-2026 All rights reserved.
//

#import "AB.h"

@interface ABUtilities : NSObject

+ (void)postFileEvents;
+ (BehaviorSetting *)getBehaviorSetting;
+ (StimSetting *)getStimSetting;
+ (void)initializeQuest;
+ (void)requestReset;
+ (void)reset;
+ (float)spikeRateFromStimValue:(float)normalizedValue;
+ (void)updateBlockStatus;


+ (void)dumpArray:(NSArray *)array;

@end
