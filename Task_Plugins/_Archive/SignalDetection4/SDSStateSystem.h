//
//  SDSStateSystem.h
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDS.h"
#import "SDSDigitalOut.h"

#define		kFixOnSound				@"fixon"
#define		kFixateSound			@"fixate"
#define		kStimOnSound			@"stimon"
#define		kStimOffSound			@"stimoff"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"Wrong"
#define 	kFailedSound		    @"Wrong"
#define 	kBrokeSound		        @"200Hz100msSq" //Different sound for wrong and broke trials

#define     kFAProb                 0.05

extern long                 currentStimType;
extern long					eotCode;			// End Of Trial code
extern long                 numBonus;           // number of bonus rewards
extern long                 bonusTimerCount;
extern BOOL                 tooFastBool;        // used for the bonus reward feature (2013-12-02)
extern LLEyeWindow			*fixWindow;
extern LLEyeWindow			*nonTargetWindow;
extern LLScheduleController *scheduler;
extern LLEyeWindow			*targetWindow;
extern TrialDesc			trial;

@interface SDSStateSystem : LLStateSystem {

}

@end

