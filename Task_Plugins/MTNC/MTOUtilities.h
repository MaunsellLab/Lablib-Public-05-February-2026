//
// MTOUtilities.h
// MTNC
//
// Copyright 2013-2026 All rights reserved.
//

#import "MTO.h"

@interface MTOUtilities : NSObject

+ (void)postFileEvents;
+ (float)directionDegForIndex:(long)contIndex;
+ (NSPoint)gaborAziEleDeg:(LocType)whichGabor;
+ (BehaviorSetting *)getBehaviorSetting;
+ (StimSetting *)getStimSetting;
+ (void)initializeQuest;
+ (float)randUnitInterval:(long *)idum;
+ (void)requestReset;
+ (void)reset;
+ (float)spikeRateFromStimValue:(float)normalizedValue;
+ (NSString *)stringForStimDescEntry:(NSArray *)stimList entryIndex:(long)index trialDesc:(TrialDesc)trial;
+ (void)updateBlockStatus;

@end
