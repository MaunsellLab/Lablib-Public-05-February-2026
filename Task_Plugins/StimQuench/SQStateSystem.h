//
// SQStateSystem.h
//
// Copyright 2006-2026 All rights reserved.
//

#import "SQ.h"

#define     kFAProb                 0.20

extern long                 currentStimType;
extern long					SQEotCode;			// End Of Trial code
extern BOOL                 waitingForQuench;
extern TrialDesc			trial;

@interface SQStateSystem : LLStateSystem {

}

@end

