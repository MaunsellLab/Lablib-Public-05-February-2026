//
//  HAStateSystem.h
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "HA.h"

#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
//#define 	kCorrectSound			@"CorrectWord"
#define 	kNotCorrectSound		@"NotCorrect"
//#define 	kWrongSound				@"WrongWord"
//#define 	kFailedSound			@"TryAgain"
#define 	kCorrectSound			@"GoodJob"
#define 	kWrongSound				@"TryAgain"
#define 	kFailedSound			@"PleaseRespond"

#define		kDigitOutTrialStartEvent	0x0010
#define		kDigitOutTrialStartData		0x0011
#define		kDigitOutTrialEndEvent		0x0020
//here try use the eotCode
#define		kDigitOutTrialEndData		0x0021

#define		kDigitOutImageIndexEvent	0x0030
#define		kDigitOutTestStartEvent		0x0040
#define		kDigitOutTestStartData		0x0041

#define		kDigitOutStimOnEvent		0x0050
#define		kDigitOutStimOnData			0x0051
#define		kDigitOutStimOffEvent		0x0060
#define		kDigitOutStimOffData		0x0061

enum {kFirst, kSecond, kIntervals};

typedef struct {
	//short	validMapStims;
	//long	targetMS;
	long	stimulusType;
	short	targetCount;
} TrialDesc;

extern BOOL				fixated;
extern BOOL				hadLeverDown;
extern long 			eotCode;			// End Of Trial code
extern LLEyeWindow		*fixWindow;
extern long				intervalIndex;
extern LLScheduleController *scheduler;
extern TrialDesc		trial;

@interface HAStateSystem : LLStateSystem {

	long			stimType;
}

@end
