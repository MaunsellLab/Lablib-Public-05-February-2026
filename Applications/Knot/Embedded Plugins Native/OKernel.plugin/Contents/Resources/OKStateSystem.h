//
//  OKStateSystem.h
//
//  Copyright 2018-2024 All rights reserved.
//

#import "OK.h"
#import <Lablib/LLNoiseProfile.h>
#import <Lablib/LLStateSystem.h>
#import <Lablib/LLSystemUtil.h>

extern long                 currentStimType;
extern long					eotCode;			// End Of Trial code
extern LLNoiseProfile       *profile;
extern TrialDesc			trial;

@interface OKStateSystem : LLStateSystem {

}

@end

