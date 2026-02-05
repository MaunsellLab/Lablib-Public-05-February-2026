//
//  MSSStateSystem.h
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSS.h"
#import "Quest.h"

#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"NotCorrect"
#define		kQUESTCondition			0

enum {kFirst, kSecond, kIntervals};

typedef struct {
	long	stimulusType;
	long	stimulusIndex;
	float   stimulusValue;
	long	stimulusInterval;
	float   respAziDeg;
	float   respEleDeg;
} TrialDesc;

extern long 			eotCode;			// End Of Trial code
extern LLEyeWindow		*fixWindow;
extern long				intervalIndex;
extern BOOL				leverIsDown;
extern Quest			*q;
extern LLEyeWindow		*respWindows[kIntervals];
extern LLScheduleController *scheduler;
extern TrialDesc		trial;

@interface MSSStateSystem : LLStateSystem {

	BOOL questOpen;
}

@end

