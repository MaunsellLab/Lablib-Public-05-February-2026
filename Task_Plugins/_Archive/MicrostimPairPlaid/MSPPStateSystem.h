//
//  MSPPStateSystem.h
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPP.h"

#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"NotCorrect"

enum {kNoInterval = -2, kNoIntervalSelected, kFirstInterval = 0, kSecondInterval, kIntervals};

typedef struct {
	long	stimulusType;
	long	stimulusIndex;
	long	stimulusIndex0;
	long	stimulusIndex1;
	long	dominantIndex;
	float   stimulusValue0;
	float   stimulusValue1;
	long	stimulusInterval;
	float   respAziDeg;
	float   respEleDeg;
	long	trialNumber;	//Incheol modification to keep track of trail count in lablib data file
} TrialDesc;

extern long 			eotCode;			// End Of Trial code
extern LLEyeWindow		*fixWindow;
extern long				intervalIndex;
extern BOOL				leverIsDown;
extern LLScheduleController *scheduler;
extern LLEyeWindow		*respWindows[kIntervals];
extern long				stimulusCorrects[kIntervals][kMaxLevels][kMaxLevels];
extern long				stimulusTotals[kIntervals][kMaxLevels][kMaxLevels];
extern TrialDesc		trial;

@interface MSPPStateSystem : LLStateSystem {


}

@end

