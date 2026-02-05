//
//  CUStateSystem.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CU.h"
#import "CUUtilityFunctions.h"

#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"NotCorrect"

extern long					eotCode;			// End Of Trial code
extern NSPoint              fixStartDeg;        // where fixation started
extern LLEyeWindow			*fixWindow;
extern BOOL                 previousTrialInvalid;
extern BOOL                 previousTrialInstruct;
extern LLEyeWindow			*respWindow;
extern LLScheduleController *scheduler;
extern TrialDesc			trial;
extern NSTimeInterval       trialEndTimeS;
extern LLEyeWindow			*wrongWindow;

@interface CUStateSystem : LLStateSystem {

}

@end

