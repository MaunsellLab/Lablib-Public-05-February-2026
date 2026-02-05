//
//  SRFMStateSystem.h
//  Fixate Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "SRFM.h"
#import "SRFMStimListController.h"
#import "SRFMDigitalOut.h"

#define		kFixOnSound				@"6C"
#define		kFixateSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"NotCorrect"

#define		kMaxLength		100


typedef struct {
	long	trialDurMS;
} TrialDesc;

typedef struct {
	double	stimAziDeg[kMaxLength];
	double	stimEleDeg[kMaxLength];
	double	stimDir[kMaxLength];
	double	stimSpeed[kMaxLength];
	double	stimSFreq[kMaxLength];
	double	stimTFreq[kMaxLength];
	long	stimNum;
	long	stimIndex;
	long	stimState[kMaxLength];
} SRFMstimDesc;
	
extern long 			eotCode;			// End Of Trial code
extern LLEyeWindow		*fixWindow;

@interface SRFMStateSystem : LLStateSystem {
@public
	SRFMstimDesc			stimdesc;
	TrialDesc				trial;
}

- (BOOL)running;
- (BOOL)startWithCheckIntervalMS:(double)checkMS;	// start the system running
- (void)stop;										// stop the system

@end

extern SRFMStateSystem	*stateSystem;

