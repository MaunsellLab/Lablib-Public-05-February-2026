//
//  SDRStateSystem.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDR.h"

#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"NotCorrect"
//#define 	kFailedSound		    @"NotCorrect"
#define 	kBrokeSound		        @"200Hz100msSq" //Different sound for wrong and broke trials

#define     kFAProb                 0.20

extern long                 currentStimType;
extern long					eotCode;			// End Of Trial code
extern long                 numBonus;           // number of bonus rewards
extern long                 bonusTimerCount;
extern BOOL                 tooFastBool;        // used for the bonus reward feature (2013-12-02)
extern LLEyeWindow			*fixWindow;
extern LLScheduleController *scheduler;
extern LLEyeWindow			*respWindow;
extern TrialDesc			trial;

@interface SDRStateSystem : LLStateSystem {

}

@end

