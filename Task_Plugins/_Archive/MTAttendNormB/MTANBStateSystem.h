//
//  MTANBStateSystem.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANB.h"
#import "Quest.h"
#import "MTANBDigitalOut.h"

#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"NotCorrect"
//#define		kThresholdCriterion		0.82
//#define		KDifficultCriterion		0.70

extern short				attendLoc;
extern long					eotCode;					// End Of Trial code
extern long					extendedEotCode;			// End Of Trial code
extern LLEyeWindow			*fixWindow;
extern LLScheduleController *scheduler;
extern LLEyeWindow			*respWindows[kNumStim];
extern Quest				*q[kNumStates];
extern TrialDesc			trial;

@interface MTANBStateSystem : LLStateSystem {

	BOOL	questOpen;
	long	stimType;
}

@end

