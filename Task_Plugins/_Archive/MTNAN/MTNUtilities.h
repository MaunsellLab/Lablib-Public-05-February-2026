//
//  MTNUtilities.h
//  MTNAN
//
//  Created by Bram on 4/18/13.
//

#import "MTN.h"

@interface MTNUtilities : NSObject

+ (float)contrastForIndex:(long)contIndex;
+ (float)directionDegForIndex:(long)contIndex;
+ (NSPoint)gaborAziEleDeg:(LocType)whichGabor;
+ (BehaviorSetting *)getBehaviorSetting;
+ (StimSetting *)getStimSetting;
+ (void)initializeQuest;
+ (short)minStimDone:(short *)stimDone;
+ (void)postFileEvents;
+ (float)randUnitInterval:(long *)idum;
+ (void)requestReset;
+ (void)reset;
+ (float)spikeRateFromStimValue:(float)normalizedValue;
+ (NSString *)stringForStimDescEntry:(NSArray *)stimList entryIndex:(long)index trialDesc:(TrialDesc)trial;
+ (void)updateBlockStatus;

@end
