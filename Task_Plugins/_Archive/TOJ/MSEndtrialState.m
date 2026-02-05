//
//  MSEndtrialState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSEndtrialState.h"
#import "UtilityFunctions.h"
#import "MS.h"
#import "TOJ.h" 
//sma imported TOJ.h so that SOAArray shows up here
 //sma added #import MS.h so that myParameters is accessible all through the code

#define kMinRewardMS	10
#define kMinTrials		4
#define kMaxEOTRewardArray		20

@implementation MSEndtrialState

- (long)juiceMS;
{
    long juiceMS, stimIndex;
	long baseMS, trialsPerBlock;
//	long interval;
	float minRewardMS, maxRewardMS, rewardStepMS, sqrtFactor;
//	long eotRewardArray[kMaxEOTRewardArray];
	
//	double fractions[kIntervals];
	double fracts[2];
    long leverConditions;
	long mySOACounter;
	long signFinder;
	//long signConditions;
	
	signFinder= (trial.SOAMS < 0) ? 0 : 1;
	trial.soaSignFinder=signFinder;

	stimIndex = trial.stimulusIndex;
	juiceMS = [[task defaults] integerForKey:MSRewardMSKey]; 
	//blockDesc.rewardMS= juiceMS;
//	blockDesc.rewardJitterPC= [[task defaults] integerForKey:MSRewardJitterPCKey];
	

// Jitter the reward 

	juiceMS += juiceMS * ((rand() % 20000) - 10000.0) / 10000.0 * 
				[[task defaults] integerForKey:MSRewardJitterPCKey] / 100.0;	
				baseMS = juiceMS;
	        //    trial.juiceInThisTrial=juiceMS;
// Adjust the reward based on the intensity of the stimulus

	if ((trialsPerBlock = [trialBlock trialsPerBlock]) > 1) {
		sqrtFactor = sqrt([[task defaults] floatForKey:MSRewardFactorKey]);
		minRewardMS = baseMS / sqrtFactor;
		maxRewardMS = baseMS * sqrtFactor;
		rewardStepMS = (maxRewardMS - minRewardMS) / ([trialBlock trialsPerBlock] - 1);
		//juiceMS = minRewardMS + rewardStepMS * (([trialBlock trialsPerBlock] - 1) - stimIndex);
	}
	

// Adjust the reward based on position bias of the subject

//	if (MIN(intervalTotals[kFirst][stimIndex], intervalTotals[kSecond][stimIndex]) >= kMinTrials) {
//		for (interval = 0; interval < kIntervals; interval++) {
//			fractions[interval] = 
//				intervalCorrects[interval][stimIndex] / (double)intervalTotals[interval][stimIndex];
//		}
//		if (trial.stimulusInterval == 0) {
//			juiceMS = (1.0 - fractions[kFirst] + fractions[kSecond]) * juiceMS + kMinRewardMS;
//		}
//		else {
//			juiceMS = (1.0 + fractions[kFirst] - fractions[kSecond]) * juiceMS + kMinRewardMS;
//		}
//	}
	
	//if (MIN(myIntervalTotals[signFinder][kLeverMatch], myIntervalTotals[signFinder][kLeverNonMatch]) >= 1) {
	//if (MIN(MIN(myIntervalTotals[0][kLeverMatch], myIntervalTotals[0][kLeverNonMatch]), MIN(myIntervalTotals[1][kLeverMatch], myIntervalTotals[1][kLeverNonMatch])) >=1000) {	
	if (MIN(myIntervalTotals[trial.SOAIndex][kLeverMatch], myIntervalTotals[trial.SOAIndex][kLeverNonMatch]) >= 2) {
	    for (leverConditions = 0; leverConditions < 2; leverConditions++) {
			fracts[leverConditions] = myIntervalCorrects[trial.SOAIndex][leverConditions] / (double)myIntervalTotals[trial.SOAIndex][leverConditions];
		}
		
		if (trial.leverMatchLong==kLeverMatch) {
		   juiceMS = (1.0 - fracts[kLeverMatch] + fracts[kLeverNonMatch]) * juiceMS + kMinRewardMS;
		}
		else {
		   juiceMS = (1.0 + fracts[kLeverMatch] - fracts[kLeverNonMatch]) * juiceMS + kMinRewardMS;
		}
		
		
		if (myIntervalTotals[trial.SOAIndex][kLeverMatch] + myIntervalTotals[trial.SOAIndex][kLeverNonMatch] >= 500) {
			for (leverConditions= 0; leverConditions < 2; leverConditions++) {
			   myIntervalCorrects[trial.SOAIndex][leverConditions] = myIntervalTotals[trial.SOAIndex][leverConditions]= 0.0;
			}
		}
	//	if (MIN(MIN(myIntervalTotals[0][kLeverMatch], myIntervalTotals[0][kLeverNonMatch]), MIN(myIntervalTotals[1][kLeverMatch], myIntervalTotals[1][kLeverNonMatch])) >=1) {	
		if (MIN(myIntervalTotals[trial.SOAIndex][kLeverMatch], myIntervalTotals[trial.SOAIndex][kLeverNonMatch]) >= 1) {
	    	for (mySOACounter=0 ;mySOACounter < myParameters.SOACount; mySOACounter++) {
				   NSLog(@"Reporting: fraction match for soa %ld is  %1.2f", SOADescription.SOAValuesMS[mySOACounter], myIntervalCorrects[mySOACounter][0] / (double)myIntervalTotals[mySOACounter][0]);
				   NSLog(@"Reporting: fraction non-match for soa %ld is  %1.2f", SOADescription.SOAValuesMS[mySOACounter], myIntervalCorrects[mySOACounter][1] / (double)myIntervalTotals[mySOACounter][1]);
			   
			}
		}
    }
	//NSLog(@"juiceMS %d", juiceMS); 
	trial.juicemSec = baseMS;
	trial.juiceInThisTrial = juiceMS;

	return juiceMS;
}

- (void)stateAction {

	long trialCertify, value;
	//long signConditions; 
	//long mySOACounter;
	
	//NSArray *SOAArray;
	//long SOAValuesMS;
	//SOADesc SOADescription;
	//NSLog(@"sma: TRIAL.SOAMS is %d, TRIAL.tiltAnglePairFirstLong is %d",trial.SOAMS,  trial.tiltAnglePairFirstLong);
	//NSLog(@"sma: TRIAL NUMBER IS %d",myParameters.totalTrialsDone+1);

	
   // [stimuli setFixSpot:YES]; // 062810 sma changed temp to YES, , then commented it
  //  [stimuli setTargets:NO contrast0:0 contrast1:0];
	//[stimuli erase]; //062810 sma commented
	//[stimuli setFixSpot:YES]; //062810 sma added
//	[[task dataDoc] putEvent:@"stimulusOff" withData:&trial.stimulusIndex];//sma: I'm not using stimuulsIndex, but since other places  putEvent:@"stimulusOff" has got data with it, i'll keep it the way it is.
	
// The computer may have failed to create the display correctly.  We check that now
// If the computer failed, the monkey will still get rewarded for correct trial,
// but the trial will be done over.  Other computer checks can be added here.
	

	trialCertify = 0;
	if (![[stimuli monitor] success]) {  //JHRM commented so that the computer count (missed-frame trial count does not increase every trial )
		trialCertify |= (0x1 << kCertifyVideoBit);
	}
	expireTime = [LLSystemUtil timeFromNow:0];					// no delay, except for breaks (below)
	trial.eotCode= eotCode;
		
	switch (eotCode) {
	case kEOTCorrect:
		
		[task performSelector:@selector(doJuice:) withObject:self];
		//[stimuli setFixSpot:YES]; //062810 sma added 
		if (trialCertify == 0) {
			[trialBlock countCurrentTrial:YES];
		}
			
	//	NSLog(@"SOA Sign is %d, lever is %d",trial.soaSignFinder, trial.leverMatchLong);
		myIntervalCorrects[trial.SOAIndex][trial.leverMatchLong]++;
		myIntervalTotals[trial.SOAIndex][trial.leverMatchLong]++;
			
		break;

	case kEOTBroke:
//		if (stateSystem->brokeDuringStim) {
			if (![task writingDataFile] && [[task defaults] boolForKey:MSCountBreakKey]) 
			if ([[task defaults] boolForKey:MSBlankScreenKey]) {
				[stimuli blackScreen];
			}
			expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSBreakPunishMSKey]];
//		}
		
	case kEOTFailed:// Failed to release during non-match leverResp stimulus: an instance of wrong (I dont have any kEOTWrong)
		intervalTotals[trial.stimulusInterval][trial.stimulusIndex]++;
		if (trialCertify == 0) {
			[trialBlock countCurrentTrial:NO];
		}
		if ([[task defaults] boolForKey:MSDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];//failed sound?
			//expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSBreakPunishMSKey]];

		}
		break;

		
	case kEOTLeverEarly:// another instance of wrong (I dont have any kEOTWrong)

		intervalTotals[trial.stimulusInterval][trial.stimulusIndex]++;
	    myIntervalTotals[trial.SOAIndex][trial.leverMatchLong]++;

		if (trialCertify == 0) {
			[trialBlock countCurrentTrial:NO];
		}
		if ([[task defaults] boolForKey:MSDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];
		}
		break;		
		
	case kEOTLeverBroke:// happens when releases lever during interval 1 or interval 2; monkey should wait till lever resp stimuli appear  						
		if (![task writingDataFile] && [[task defaults] boolForKey:MSCountBreakKey]) //NOT SURE whether use same MSCountBreakKey or not
		if ([[task defaults] boolForKey:MSBlankScreenKey]) {
			[stimuli blackScreen];
		}
	//	if (trialCertify == 0) {
	//		[trialBlock countCurrentTrial:NO];
	//	}
		if ([[task defaults] boolForKey:MSDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];//change to a LeverBrokeSound
		}
	
	
		break;
		
	case kEOTLeverNotReleased:
			
		//	NSLog(@"SOA Sign is %d, lever is %d",trial.soaSignFinder, trial.leverMatchLong);
			myIntervalTotals[trial.SOAIndex][trial.leverMatchLong]++;

		
		if (trialCertify == 0) {
			[trialBlock countCurrentTrial:NO];
		}
		
		if ([[task defaults] boolForKey:MSDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];//change to a LeverBrokeSound
		}
		//expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSBreakPunishMSKey]];

		break;
			
		
	default:
	
		if ([[task defaults] boolForKey:MSDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];
		}
		break;
	}

	myParameters.blockList[trial.SOAIndex][trial.whichTilt][trial.blockIndex]++; 
	myParameters.trialsInBlockDone++;
	myParameters.totalTrialsDone++;
	
//	for (mySOACounter=0; mySOACounter < myParameters.SOACount; mySOACounter++) {
//		NSLog(@" OH: Match corrects of SOA  %d is %d, out of %d",SOADescription.SOAValuesMS[mySOACounter], myIntervalCorrects[mySOACounter][kLeverMatch], myIntervalTotals[mySOACounter][kLeverMatch]);
//		NSLog(@" OH: Non-match corrects of SOA %d is %d, out of %d",SOADescription.SOAValuesMS[mySOACounter], myIntervalCorrects[mySOACounter][kLeverNonMatch], myIntervalTotals[mySOACounter][kLeverNonMatch]);
//	}
	 
	      //  myParameters.sessionTrialsdone++;

		
			NSLog(@"in trial No %ld, eotCode was %ld, long was %ld", myParameters.totalTrialsDone, eotCode,trial.leverMatchLong);
//			if (myParameters.blockList[trial.SOAIndex][trial.whichTiltIndex][trial.blockIndex]==myParameters.repetitionsPerBlock+ myParameters.myBlocksDone) {
			if (myParameters.blockList[trial.SOAIndex][trial.whichTiltIndex][trial.blockIndex]==myParameters.repetitionsPerBlock*(1 + myParameters.myBlocksDone)) {

		//	NSLog(@"i've got to removeCondition since removeCondition = YES");
			    removeCondition = YES;
				if (myParameters.trialsInBlockDone== myParameters.conditionsPerBlock * myParameters.repetitionsPerBlock) {//the current block has been done
					myParameters.myBlocksDone++;//sma: I'm not using it, but used a lot in the original code obtained from JHRM
					trial.blockIndex++;
					removeCondition = NO;
					if ( myParameters.myBlocksDone==myParameters.blockLimit) {
						NSLog(@"total blocks required has been shown to the monkey");
						[task setMode:kTaskIdle];
						//quit program
					}
					else { //start another block from beginning
						myParameters.trialsInBlockDone=0;  
						//goto intertrial state
					}
				}
				else {//goto intertrial, remove this one condition and make a new truncatedArray
					//continue, nothing speacial needed to be done
				}
				}
			else {//nothing special to do, go back to intertrial and nothing needs to be modified
			}
		
	value = [trialBlock trialsDoneCurrentBlock];
	[[task dataDoc] putEvent:@"blockTrialsDone" withData:(void *)&value];
	value = [trialBlock blocksDone];
	[[task dataDoc] putEvent:@"blocksDone" withData:(void *)&value];
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
	[[task synthDataDevice] setSpikeRateHz:2.5 atTime:[LLSystemUtil getTimeS]];
    [[task synthDataDevice] setEyeTargetOff];
    [[task synthDataDevice] doLeverUp];
	if (resetFlag) {
		reset();
        resetFlag = NO;
	}
	
//	if (eotCode== kEOTLeverNotReleased) {
//		expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSBreakPunishMSKey]];
//			}
	
    if ([task mode] == kTaskStopping) {						// Requested to stop
        [task setMode:kTaskIdle];
	}
}

- (NSString *)name;
{
    return @"Endtrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"Idle"];
    }
	
	
//	if ([[task defaults] boolForKey:MSLeverRequiredKey]  &&  !touchingLever && ((eotCode == kEOTLeverNotReleased) || (eotCode == kEOTFailed )) )  { 
	
	if ([[task defaults] boolForKey:MSLeverRequiredKey]  &&  touchingLever && (leverisDownFlag==NO) ) {
	    leverisDownFlag= YES;
		[[task dataDoc] putEvent:@"leverIsDown"];
	}
	
	if ([[task defaults] boolForKey:MSLeverRequiredKey]  &&  !touchingLever && (leverisDownFlag==YES) )  { 
		leverisDownFlag= NO;
		[[task dataDoc] putEvent:@"leverIsUp"]; 
		return [[task stateSystem] stateNamed:@"Intertrial"];
	}
	
//	if ([[task defaults] boolForKey:MSLeverRequiredKey]  && !touchingLever)  { 
//		leverisDownFlag= NO;
	//	NSLog(@"lever just released in EndTrial");
//		return [[task stateSystem] stateNamed:@"Intertrial"];
//	}
	
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"Intertrial"];
	//	return [[task stateSystem] stateNamed:@"PostReward"];
		
	}
	else {
		return nil;
	}
}

- (void)reset {
	
	long interval, level;
	long leverConditions, mySOACounter;
	
	for (interval = 0; interval < kIntervals; interval++) {
		for (level = 0; level < kMaxLevels; level++) {
			intervalCorrects[interval][level] = intervalTotals[interval][level] = 0.0;
		}
	}
	for (mySOACounter=0; mySOACounter < myParameters.SOACount; mySOACounter++)  {
		for (leverConditions= 0; leverConditions < 2; leverConditions++) {
			myIntervalCorrects[mySOACounter][leverConditions] = myIntervalTotals[mySOACounter][leverConditions]= 0.0;
		}
	}
}

@end
