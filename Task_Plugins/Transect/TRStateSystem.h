//
// TRStateSystem.h
//
// Copyright 2006-2026 All rights reserved.
//

#import "TR.h"
#import <Lablib/LLStateSystem.h>

#define     kFAProb                 0.20

extern long                 currentStimType;
extern long					eotCode;			// End Of Trial code
extern BOOL                 waitingForQuench;
extern TrialDesc			trial;

@interface TRStateSystem : LLStateSystem {

}

@end

