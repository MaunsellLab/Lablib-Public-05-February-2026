//
//  MSStateSystem.h
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MS.h"

#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"NotCorrect"

enum {kFirst, kSecond, kIntervals};

typedef struct {
	long	stimulusType;
	long	stimulusIndex;
	float   stimulusValue;
	long	stimulusInterval;
//	float   respAziDeg; //sma: not used in my code
//	float   respEleDeg; //sma: not used in my code
	long    tiltAnglePairFirstLong; //sma added: 0 is tiltAngle pair comes first, 1 tiltAngle pair comes second
	long    leverMatchLong; //sma added: 1 lever stimulus is match, 0 lever stimulus is non-match
	long	randomFirstMatchOrSecondNonMatchLong;
	float   tiltRadian;//sma: see whether float or long needed
	long	whichTilt; // the tilt used for the current trial
	long	SOAMS;
	long    randomNumber;
	long	SOAIndex;
	long	whichTiltIndex;  //the tilt for this trial saved in blockList[][][]
	long	blockIndex; 
//	float	colorWhiteFloat; // the white level of stimulus
//	float	colorDimBackGroundFloat;//the gray level of the other pair (for non-match training)
//	float	colorGreenFloat; //the green level of the lever stimuuls
//	float	colorDimGreenFloat;// the dark green level of the lever stimulus (for non-matching training) 
	long    juicemSec;
	long    juiceInThisTrial;
	float   errorRatio;
	BOOL    useZero;
	long    eotCode;//sma added 11 feb 09
	long    soaSignFinder; // 0 for soa < 0; 1 for SOA > 0

} TrialDesc;

extern long				eotCode;			// End Of Trial code
extern LLEyeWindow		*fixWindow;
extern long				intervalIndex;
extern BOOL				touchingLever;
extern LLScheduleController *scheduler;
extern LLEyeWindow		*respWindows[kIntervals];
extern TrialDesc		trial;
extern BOOL             removeCondition;	  //sma added, whether one particular condition should be removed since all of its repetitions are done 


@interface MSStateSystem : LLStateSystem {

}

@end

