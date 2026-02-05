//
// SDTStateSystem.h
// Signal Detection 5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDT.h"

extern long                 currentStimType;
extern long					eotCode;			// End Of Trial code
extern BOOL                 tooFastBool;        // used for the bonus reward feature (2013-12-02)
extern LLEyeWindow			*fixWindow;
extern LLEyeWindow			*nonTargetWindow;
extern LLEyeWindow			*targetWindow;
extern TrialDesc			trial;

@interface SDTStateSystem : LLStateSystem {

}

@end

