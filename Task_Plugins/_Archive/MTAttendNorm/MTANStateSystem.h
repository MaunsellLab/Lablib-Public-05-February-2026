//
//  MTANStateSystem.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTAN.h"
#import "Quest.h"
#import "MTANDigitalOut.h"

#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"NotCorrect"
#define		kThresholdCriterion	0.82

extern short				attendLoc;
extern long					eotCode;					// End Of Trial code
extern long					extendedEotCode;			// End Of Trial code
extern LLEyeWindow			*fixWindow;
extern LLScheduleController *scheduler;
extern LLEyeWindow			*respWindows[kNumStim];
extern Quest				*q;
extern TrialDesc			trial;

@interface MTANStateSystem : LLStateSystem {

	BOOL	questOpen;
	long	stimType;
}

@end

