//
//  MTFStateSystem.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTF.h"
#import "Quest.h"
#import "MTFDigitalOut.h"

#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"NotCorrect"
#define		kQUESTCondition			0

extern long					eotCode;			// End Of Trial code
extern LLEyeWindow			*fixWindow;
extern LLScheduleController *scheduler;
extern Quest				*q;
extern LLEyeWindow			*respWindow;
extern TrialDesc			trial;

@interface MTFStateSystem : LLStateSystem {

	BOOL	questOpen;
	long	stimType;
}

@end

