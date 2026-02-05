//
//  MSIntertrialState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSIntertrialState.h"
#import "UtilityFunctions.h"
#import "MS.h"
#import "TOJ.h"

// sma added MS.h since myParamreters was not known to other files
// sma added TOJ.h to make UpdateStimValues accessible in IntertrialState

@implementation MSIntertrialState

- (void)stateAction;

{
	NSLog(@"TOUCHING is %d", touchingLever);
	//making the IntertrialInterval period so that the match and non-match trials have equal lengths (monkey's tendency to release lever will not lead to getting to the next trial earlier)
	expireTime = (trial.leverMatchLong==1) ? [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSIntertrialMSKey]] :  [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSIntertrialMSKey]+ [[task defaults] integerForKey:MSLeverTarget1DurMSKey]];
	
	//expireTime= [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSIntertrialMSKey]]; //for Mani training (initial phase i will use this)
	
	//	stimulusValue = (trial.stimulusInterval == kFirstInterval) ? trial.stimulusValue : 0;
	//sma commented the following line 
	//eotCode = kEOTCorrect;							// Default eot code is correct
	//expireTime= ((trial.eotCode==6)||(trial.eotCode==7)) ? [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSIntertrialMSKey]+ expireTime] : expireTime; 
	//expireTime= ((trial.eotCode==6)||(trial.eotCode==7)) ? [LLSystemUtil timeFromNow: 4500] : expireTime; 
//expireTime = [LLSystemUtil timeFromNow: newExpireTime];
	brokeDuringStim = NO;				// flag for fixation break during stimulus presentation	, sma does not use
	[stimuli erase];								// clear any blanked screen
	trial.stimulusIndex = [trialBlock nextTrialIndex];
	//sma moved the following check to MSEndTrialState.m
	//if (trial.stimulusIndex < 0) {		// no trials remaining
	//	NSLog(@"trial.stimIndex is< 0"); //sma:I didnt add
	//	[task setMode:kTaskIdle];
	//	return;
	//}
	[stimuli configureStimuli];
	[task updateStimValues];
	
	long repetitionsPerBlock = [[task defaults] integerForKey:MSRepetitionsPerBlockKey];
	long blockLimit = [[task defaults] integerForKey:MSBlockLimitKey];
//	long index;
//	long index2=0;
	long conditionsPerBlock;
//	long SOAIndex, tiltIndex ;
	long blockIndex=0;
	//long counter=0;
	
	myParameters.repetitionsPerBlock= repetitionsPerBlock;
	myParameters.blockLimit= blockLimit;
	trial.stimulusValue = valueFromIndex(trial.stimulusIndex, getStimParams(trial.stimulusType));  //Amy-Specific
	trial.stimulusInterval = rand() % 2; //Amy-Specific
	myParameters.conditionsPerBlock= myParameters.SOACount * myParameters.tiltsUsed;
	trial.blockIndex=blockIndex;
	conditionsPerBlock=myParameters.conditionsPerBlock;
	myParameters.trialsPerBlock= myParameters.repetitionsPerBlock * myParameters.conditionsPerBlock;
	myParameters.totalTrialsInAllBlocks= myParameters.trialsPerBlock * myParameters.blockLimit;
	
/*	
	if (myParameters.totalTrialsDone==0) { //only the very first time should this run
		for (SOAIndex = 0 ;SOAIndex < myParameters.SOACount; SOAIndex++) {
			for (tiltIndex= 0 ; tiltIndex < myParameters.tiltsUsed; tiltIndex++) { //sma: It will have 2 columns anyway, since its pre-defined in this manner
			   for (blockIndex= 0; blockIndex < (myParameters.blockLimit* myParameters.repetitionsPerBlock); blockIndex++) {
				  myParameters.blockList[SOAIndex][tiltIndex][blockIndex] = 0;
				  counter++; //sma: checks how many elements exist in blockList
			   }
			}
		}
	}
	if (myParameters.trialsInBlockDone==0) { //ie the very first you run the program OR previous block completed and I'm at the beginning of a new block
		removeCondition = NO;
		myParameters.arrayLength= myParameters.conditionsPerBlock;
		for (index=0; index < myParameters.conditionsPerBlock; index++) {
			myParameters.conditionsArray[index] = index;
			myParameters.newTruncatedArray[index]  = index;	
			myParameters.oldTruncatedArray[index]  = index;	
		}
	}
	
	if (removeCondition == YES) {
		myParameters.arrayLength=myParameters.arrayLength - 1;
		for (index= 0; index < myParameters.conditionsPerBlock; index++) {
			if  (myParameters.oldTruncatedArray[index]==myParameters.newTruncatedArray[trial.randomNumber]) {
			//do nothing
		    }
		    else {
				myParameters.newTruncatedArray[index2]=myParameters.oldTruncatedArray[index];
				index2++;
		   }
		}
		removeCondition = NO;
		for (index= 0; index < myParameters.conditionsPerBlock; index++) {
			myParameters.oldTruncatedArray[index]=myParameters.newTruncatedArray[index];
		}
	} 
	
	*/
//	trial.randomNumber=rand() % myParameters.arrayLength; //will get shorter after truncation
//	trial.whichTiltIndex=floor((myParameters.newTruncatedArray[trial.randomNumber]) / myParameters.SOACount) ;
//	trial.SOAIndex=(myParameters.newTruncatedArray[trial.randomNumber]) % myParameters.SOACount ;
//	trial.tiltRadian= myParameters.tiltArray[trial.whichTiltIndex]; //the angle in radian
//	trial.whichTilt= trial.whichTiltIndex; //; 0= alpha, 1 = alpha + pi/4
//	trial.SOAMS = SOADescription.SOAValuesMS[trial.SOAIndex]; 
	
//	trial.randomNumber= 2;// rand() % myParameters.arrayLength; //will get shorter after truncation // REDUNDANT, NOT USED COMMENTED ON 062811
	trial.whichTiltIndex= 0;//floor((myParameters.newTruncatedArray[trial.randomNumber]) / myParameters.SOACount) ;
	//trial.SOAIndex= (rand() % 2) *2 +1;//(myParameters.newTruncatedArray[trial.randomNumber]) % myParameters.SOACount ;
	trial.SOAIndex= rand() % myParameters.SOACount; 
	trial.tiltRadian=  [[task defaults] floatForKey:MSStimTiltDegKey]* kPI/180;// myParameters.tiltArray[trial.whichTiltIndex]; //the angle in radian
	trial.whichTilt= 0;//trial.whichTiltIndex; //; 0= alpha, 1 = alpha + pi/4
	trial.SOAMS= SOADescription.SOAValuesMS[trial.SOAIndex];
	NSLog(@"soa is %d",trial.SOAMS);
		
	blockDesc.rewardMS= [[task defaults] integerForKey:MSRewardMSKey];
	blockDesc.rewardJitterPC= [[task defaults] integerForKey:MSRewardJitterPCKey];
	blockDesc.fixWindowWidthDeg=[[task defaults] floatForKey:MSFixWindowWidthDegKey];
	blockDesc.SOAMinMS = [[task defaults] floatForKey:MSSOAMinMSKey];
	blockDesc.SOAMaxMS = [[task defaults] floatForKey:MSSOAMaxMSKey];
	
	if ([[task defaults] boolForKey:MSRandomFirstMatchOrSecondNonMatchKey]) {// 0: tilt=firstAngle, lever= match; 1: tilt = secondAngle, lever = non-match
		trial.randomFirstMatchOrSecondNonMatchLong=rand() % 2;
		if (trial.randomFirstMatchOrSecondNonMatchLong == 0) {
			trial.leverMatchLong=kLeverMatch;
			trial.SOAMS= trial.SOAMS;
		}
		else {
			trial.leverMatchLong=kLeverNonMatch;
			trial.SOAMS= (-1) * trial.SOAMS;
		}
	}
	
	//whether the trial is match or non-match
	else if  ([[task defaults] boolForKey:MSLeverRandomResponseKey]) { //when SOA=0, MSLeverRandomResponseKey is also chosen
		trial.leverMatchLong=rand() % 2;
	}
	else if  ([[task defaults] boolForKey:MSLeverMatchResponseKey]) {
		trial.leverMatchLong=kLeverMatch;
	}
	else {
		trial.leverMatchLong=kLeverNonMatch;
	}
	//*

	// */
// update the fixation and response windows

    [fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MSFixWindowWidthDegKey]];
//	[respWindows[kFirst] setAzimuthDeg:[[task defaults] floatForKey:MSRespWindow0AziKey]]; //sma:Amy-Specific
//	[respWindows[kFirst] setElevationDeg:[[task defaults] floatForKey:MSRespWindow0EleKey]]; //sma:Amy-Specific
//	[respWindows[kSecond] setAzimuthDeg:[[task defaults] floatForKey:MSRespWindow1AziKey]]; //sma:Amy-Specific
//	[respWindows[kSecond] setElevationDeg:[[task defaults] floatForKey:MSRespWindow1EleKey]]; //sma:Amy-Specific

//	trial.respAziDeg = [respWindows[trial.stimulusInterval] azimuthDeg];  //sma:Amy-Specific
//	trial.respEleDeg = [respWindows[trial.stimulusInterval] elevationDeg]; //sma:Amy-Specific
}

- (NSString *)name {

    return @"Intertrial";
}

- (LLState *)nextState {
	
	if ([[task defaults] boolForKey:MSLeverRequiredKey]  && !touchingLever && (leverisDownFlag==YES))  { 
		 [[task dataDoc] putEvent:@"leverIsUp"];
		leverisDownFlag= NO;
	}
	
	if ([[task defaults] boolForKey:MSLeverRequiredKey]  && touchingLever && (leverisDownFlag==NO))  { 
		 [[task dataDoc] putEvent:@"leverIsDown"]; 
		leverisDownFlag= YES;
	}
	 

    if ([task mode] == kTaskIdle) {
        eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];
    }
	
    else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"Starttrial"];
    }
    return nil;
}

@end
