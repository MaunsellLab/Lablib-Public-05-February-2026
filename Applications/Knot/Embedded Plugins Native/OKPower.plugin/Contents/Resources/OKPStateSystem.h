//
//  OKPStateSystem.h
//
//  Copyright 2018-2024 All rights reserved.
//

#import "OKP.h"
#import <Lablib/LLNoiseProfile.h>
#import <Lablib/LLStateSystem.h>
#import <Lablib/LLSystemUtil.h>

extern long					eotCode;			// End Of Trial code
extern LLNoiseProfile       *profile;
extern TrialDesc			trial;

@interface OKPStateSystem : LLStateSystem {

}

@end

