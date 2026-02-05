//
//  DCStateSystem.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DC.h"

#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"NotCorrect"

//extern short				attendLoc;
extern long					eotCode;			// End Of Trial code
extern LLEyeWindow			*fixWindow;
extern LLScheduleController *scheduler;
//extern LLEyeWindow			*respWindows[kLocations];
extern LLEyeWindow			*respWindows;
extern TrialDesc			trial;

@interface DCStateSystem : LLStateSystem {

}

@end

