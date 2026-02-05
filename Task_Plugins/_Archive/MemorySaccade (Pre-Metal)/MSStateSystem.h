//
//  MSStateSystem.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MS.h"

#define		kFixOffSound			@"5C"
#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"Wrong"

#define     kFAProb                 0.20

//extern long                 currentStimType;
extern long					eotCode;			// End Of Trial code
extern long                 rotCode;            // Result of Trial code (Thomas's custom EOT code)
extern long                 numBonus;           // number of bonus rewards
extern long                 bonusTimerCount;
extern long                 incompleteCode;
extern LLEyeWindow			*fixWindow;
extern LLScheduleController *scheduler;
extern LLEyeWindow			*respWindow;
extern TrialDesc			trial;
extern BOOL                 isSaccadeEarly;
extern BOOL                 isSaccadeTooFast;
extern BOOL                 redoError;
extern BOOL                 redoIncomplete;

@interface MSStateSystem : LLStateSystem {
    
}

@end

