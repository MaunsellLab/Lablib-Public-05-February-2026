//
//  MTCUtilities.h
//  MTCAN
//
//  Created by Bram on 4/18/13.
//

#import "MTC.h"

@interface MTCUtilities : NSObject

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
