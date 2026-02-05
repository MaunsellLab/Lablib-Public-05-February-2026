//
// STCStateSystem.h
//
// Copyright 2018-2026 All rights reserved.
//

#import "STC.h"
#import <Lablib/LLStateSystem.h>

extern long                 currentStimType;
extern long					eotCode;			// End Of Trial code
extern BOOL                 waitingForQuench;
extern TrialDesc			STCTrial;

@interface STCStateSystem : LLStateSystem {

}

@end

