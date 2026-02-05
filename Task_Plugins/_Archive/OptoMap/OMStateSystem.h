//
// OMStateSystem.h
//
// Copyright 2006-2025 All rights reserved.
//

#import "OM.h"

#define     kFAProb                 0.20

extern long                 currentStimType;
extern long					eotCode;			// End Of Trial code
extern BOOL                 waitingForQuench;
extern TrialDesc			trial;

@interface OMStateSystem : LLStateSystem {

}

@end

