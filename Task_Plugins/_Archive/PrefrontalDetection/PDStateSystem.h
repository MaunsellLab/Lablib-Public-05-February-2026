//
//  PDStateSystem.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PD.h"

#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"NotCorrect"

#define     kFAProb                 0.20

extern long                 currentStimType;
extern long					eotCode;			// End Of Trial code
extern long                 numBonus;           // number of bonus rewards
extern long                 bonusTimerCount;
extern long                 incompleteCode;
extern LLEyeWindow			*fixWindow;
extern LLScheduleController *scheduler;
extern LLEyeWindow			*respWindow;
extern TrialDesc			trial;
extern BOOL                 isSaccadeEarly;
extern BOOL                 isSaccadeTooFast;
extern BOOL                 isSaccadeWrong;
extern BOOL                 redoError;
extern BOOL                 redoIncomplete;

@interface PDStateSystem : LLStateSystem {
    
}

@end

