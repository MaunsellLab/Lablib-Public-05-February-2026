//
//  CPUtilities.h
//  ChangeProbability
//
//  Created by John Maunsell on 6/23/12.
//  Copyright (c) 2012 Harvard Medical School. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "CP.h"

@interface CPUtilities : NSObject

+ (void)announceEvents;
+ (NSPoint)azimuthAndElevationForResp:(TrialDesc)trial responseType:(long)type;
+ (BOOL)inWindow:(LLEyeWindow *)window;
+ (RepStatus *)repStatus:(BlockStatus *)pBS;
+ (void)requestReset;
+ (void)reset;
+ (void)updateBlockStatus:(BlockStatus *)blockStatus;

@end
