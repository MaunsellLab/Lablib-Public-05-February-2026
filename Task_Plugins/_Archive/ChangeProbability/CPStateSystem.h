//
//  CPStateSystem.h
//  Experiment
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CP.h"
#import "CPDigitalOut.h"

#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"NotCorrect"

extern long					eotCode;					// End Of Trial code
extern long					extendedEotCode;			// End Of Trial code
extern LLEyeWindow			*fixWindow;
extern BOOL                 previousTrialInstruct;
extern BOOL                 previousTrialInvalid;
extern LLEyeWindow			*respWindows[kStimLocs];
extern LLScheduleController *scheduler;
extern TrialDesc			trial;
extern long                 trialCount;

@interface CPStateSystem : LLStateSystem {

	long	stimType;
}

@end

