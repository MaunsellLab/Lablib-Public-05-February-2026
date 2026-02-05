//
//  SRFMStimListController.m
//  SpatialRFMap
//
//  Created by Joonyeol Lee on 7/18/05.
//  Copyright 2005. All rights reserved.
//

#import "SRFM.h"
#import "SRFMStimListController.h"

@implementation SRFMStimListController

- (id)init;
{
	if ((self = [super init]) != nil) {
		[self initVar];
	} 
	return self;
}

- (void)initVar;
{
	int		i, j, k;
	double	azi, ele, theta, theta1, theta2, radius, freq, directionDeg, temporalFreq, spatialFreq, 
			tempTheta[kMaxRowsNum], betweenRows, rangeDeg, dirMinDeg, dirMaxDeg, spatialFreqMin, spatialFreqMax, 
			speedDPS, tempFreqMin, tempFreqMax, logSpeedStep, max, min, steps;
	long	taskType, numOfPresentPRow, numOfRows, numOfDir, numOfSpatialFreq, numOfTempFreq;
	
	blocksNum = 0;
	blockFlag = NO;
	taskType = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMTaskTypeKey];

	azi = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMAzimuthRFDegKey];
	ele = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMElevationRFDegKey];
	
	switch ([[NSUserDefaults standardUserDefaults] integerForKey:SRFMStimTypeKey]) {
		case kGaborStim:
			directionDeg = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMGaborDirectionDegKey];
			temporalFreq = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMGaborTemporalFreqHzKey];
			spatialFreq = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMGaborSpatialFreqCPDKey];
			speedDPS = 0.0;
			break;
		case kDotsStim:
			directionDeg = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMDotsDirectionDegKey];
			temporalFreq = 0.0;
			spatialFreq = 0.0;
			speedDPS = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMDotsSpeedDPSKey];
			break;
	}
	
// Load default values.  These will be used for all non-varying values
	
	for (j = 0; j < kMaxRowsNum; j++) {
		for (i = 0; i < kMaxRows; i++) {
			spatialLocAzi[i][j] = azi;
			spatialLocEle[i][j] = ele;
		}
		spatialSFreq[j] = spatialFreq;
		spatialTFreq[j] = temporalFreq;
		spatialSpeedDPS[j] = speedDPS;
		spatialDir[j] = directionDeg;
	}
	
// Load the particular values for the test
	
	switch(taskType) {
		case kDirectionTask:		
			numOfDir = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfDirKey];
			dirMinDeg = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMDirMinDegKey];
			dirMaxDeg = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMDirMaxDegKey];
			theta = (dirMaxDeg - dirMinDeg) / (numOfDir - 1.0);	
			for (k = 0; k < numOfDir; k++){
				spatialDir[k] = dirMinDeg + theta * k;
			}
			break;
		case kSpeedTask:		
			steps = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfSpeedsKey];
			min = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMSpeedMinDPSKey];
			max = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMSpeedMaxDPSKey];
			logSpeedStep = (log(max) - log(min)) / (steps - 1.0);
			for (k = 0; k < steps; k++) {
				spatialSpeedDPS[k] = exp(log(min) + logSpeedStep * k);
			}
			break;
		case kSpatialFreqTask:
			numOfSpatialFreq = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfSpatialFreqKey];
			spatialFreqMin = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMSpatialFreqMinKey];
			spatialFreqMax = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMSpatialFreqMaxKey];
			freq = (spatialFreqMax - spatialFreqMin)/(double)(numOfSpatialFreq - 1);
			for (k = 0;k < numOfSpatialFreq; k++){
				spatialSFreq[k] = spatialFreqMin + freq*(double)k;
			}
			break;
		case kTemporalFreqTask:
			numOfTempFreq = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfTempFreqKey];
			tempFreqMin = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMTempFreqMinKey];
			tempFreqMax	= [[NSUserDefaults standardUserDefaults] floatForKey:SRFMTempFreqMaxKey];
			freq = (tempFreqMax - tempFreqMin) / (numOfTempFreq - 1.0);
			for (k = 0; k < numOfTempFreq; k++) {
				spatialTFreq[k] = tempFreqMin + freq * k;
			}
			break;
		case kSpatialRFTask:
			numOfPresentPRow = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfPresentPRowKey];
			numOfRows = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfRowsKey];
			betweenRows = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMBetweenRowsKey];
			rangeDeg = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMRangeDegKey];
			radius = sqrt(azi*azi + ele*ele);
			theta	= rangeDeg*kPhi/180.0;///radius;
			theta1	= acos(azi/radius);
			if (ele < 0){ 
				theta1 = 2*kPhi - theta1;
			}
			if (theta1 > 2*kPhi) {
				theta1 = theta1 - 2*kPhi;
			}
			theta2 = theta/numOfPresentPRow;
			if(numOfPresentPRow%2 == 0) {
				k = 0;
				for(i = (int)-numOfPresentPRow/2; i < (int)numOfPresentPRow/2; i++){
					tempTheta[k] = theta1 + (i+0.5)*theta2;
					k++;
				}
			}
			else {
				k = 0;
				for(i = (int)-(numOfPresentPRow-1)/2;i <= (int)(numOfPresentPRow-1)/2; i++){
					tempTheta[k]  = theta1 + i*theta2;
					k++;
				}
			}
			switch (numOfRows) {
				case 0:
					for(i=0;i<numOfPresentPRow;i++){
						tempTable[i] = i;
						spatialLocAzi[0][i] = radius*cos(tempTheta[i]);
						spatialLocEle[0][i] = radius*sin(tempTheta[i]);
					}
					break;
				case 1:
					for(i=0;i<numOfPresentPRow;i++){
						tempTable[i] = i;
						tempTable[i+numOfPresentPRow] = 16+i;
						tempTable[i+2*numOfPresentPRow] = 2*16+i;
						
						spatialLocAzi[0][i] = radius*cos(tempTheta[i]);
						spatialLocEle[0][i] = radius*sin(tempTheta[i]);
						spatialLocAzi[1][i] = (radius-betweenRows)*cos(tempTheta[i]);
						spatialLocEle[1][i] = (radius-betweenRows)*sin(tempTheta[i]);
						spatialLocAzi[2][i] = (radius+betweenRows)*cos(tempTheta[i]);
						spatialLocEle[2][i] = (radius+betweenRows)*sin(tempTheta[i]);
					}
					break;
				case 2:
					for(i=0;i<numOfPresentPRow;i++){
						tempTable[i] = i;
						tempTable[i+numOfPresentPRow] = 16+i;
						tempTable[i+2*numOfPresentPRow] = 2*16+i;
						tempTable[i+3*numOfPresentPRow] = 3*16+i;
						tempTable[i+4*numOfPresentPRow] = 4*16+i;			
						
						spatialLocAzi[0][i] = radius*cos(tempTheta[i]);
						spatialLocEle[0][i] = radius*sin(tempTheta[i]);
						
						spatialLocAzi[1][i] = (radius-betweenRows)*cos(tempTheta[i]);
						spatialLocEle[1][i] = (radius-betweenRows)*sin(tempTheta[i]);
						
						spatialLocAzi[2][i] = (radius+betweenRows)*cos(tempTheta[i]);
						spatialLocEle[2][i] = (radius+betweenRows)*sin(tempTheta[i]);
						
						spatialLocAzi[3][i] = (radius-2*betweenRows)*cos(tempTheta[i]);
						spatialLocEle[3][i] = (radius-2*betweenRows)*sin(tempTheta[i]);
						
						spatialLocAzi[4][i] = (radius+2*betweenRows)*cos(tempTheta[i]);
						spatialLocEle[4][i] = (radius+2*betweenRows)*sin(tempTheta[i]);			
					}
					break;
			}
			break;
	}
	[self initDoneTable];
}

- (void)initDoneTable
{	
	int i;
	long taskType, numOfPresentPRow, numOfRows, numOfDir, numOfSpatialFreq, numOfTempFreq, numOfSpeeds;
	
	taskType = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMTaskTypeKey];
	numOfPresentPRow = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfPresentPRowKey];
	numOfRows = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfRowsKey];
	numOfDir = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfDirKey];
	numOfSpatialFreq = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfSpatialFreqKey];
	numOfSpeeds = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfSpeedsKey];
	numOfTempFreq = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfTempFreqKey];

	
	for ( i= 0; i < kMaxLength; i++) {
		doneTable[i] = shuffList[i] = doneList[i] = -1;
	}
	switch (taskType) {
		case kDirectionTask:
			for(i = 0; i < numOfDir; i++) {
				doneTable[i] = i;
			}
			break;
		case kSpeedTask:
			for(i = 0; i < numOfSpeeds; i++) {
				doneTable[i] = i;
			}
			break;
		case kSpatialFreqTask:
			for(i=0;i<numOfSpatialFreq;i++){
				doneTable[i] = i;
			}
			break;
		case kTemporalFreqTask:
			for(i=0;i<numOfTempFreq;i++){
				doneTable[i] = i;
			}
			break;
		case kSpatialRFTask:
			switch(numOfRows){
				case 0:
					for(i=0;i<numOfPresentPRow;i++){
						doneTable[i] = i;
					}
					break;
				case 1:
					for(i=0;i<numOfPresentPRow;i++){
						doneTable[i] = i;
						doneTable[i+numOfPresentPRow] = 16+i;
						doneTable[i+2*numOfPresentPRow] = 2*16+i;
					}
					break;
				case 2:
					for(i=0;i<numOfPresentPRow;i++){
						doneTable[i] = i;
						doneTable[i+numOfPresentPRow] = 16+i;
						doneTable[i+2*numOfPresentPRow] = 2*16+i;
						doneTable[i+3*numOfPresentPRow] = 3*16+i;
						doneTable[i+4*numOfPresentPRow] = 4*16+i;			
					}
					break;
			}
			break;
	}
}

- (short)updateStimList;
{	
	int i, j = 0;
	short range = 0;
	long	taskType, numOfPresentPRow, numOfRows, numOfDir, numOfSpatialFreq, numOfTempFreq, steps;
	
	taskType = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMTaskTypeKey];
	numOfPresentPRow = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfPresentPRowKey];
	numOfRows = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfRowsKey];
	numOfDir = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfDirKey];
	numOfSpatialFreq = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfSpatialFreqKey];
	numOfTempFreq = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfTempFreqKey];

	switch(taskType) {
		case kDirectionTask:
			for(i = 0; i < numOfDir; i++){
				shuffList[i] = -1;
			}
			for(i = 0; i < numOfDir; i++) {
				if (doneTable[i] >= 0) {
					shuffList[j] = doneTable[i];
					j++;
				}
			}
			range = j;
			break;
		case kSpeedTask:
			steps = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfSpeedsKey];
			for(i = 0; i < steps; i++) {
				shuffList[i] = -1;
			}
			for(i = 0; i < steps; i++) {
				if (doneTable[i] >= 0) {
					shuffList[j] = doneTable[i];
					j++;
				}
			}
			range = j;
			break;
		case kSpatialFreqTask:
			for(i = 0;i < numOfSpatialFreq;i++){
				shuffList[i] = -1;
			}
			
			for(i = 0;i < numOfSpatialFreq;i++){
				if (doneTable[i] >=0){
					shuffList[j] = doneTable[i];
					j++;
				}
			}
			range = j;
			break;
			
		case kTemporalFreqTask:
			for(i = 0;i < numOfTempFreq;i++){
				shuffList[i] = -1;
			}
			
			for(i = 0;i < numOfTempFreq;i++){
				if (doneTable[i] >=0){
					shuffList[j] = doneTable[i];
					j++;
				}
			}
			range = j;
			break;
			
		case kSpatialRFTask:
			
			for(i = 0;i < numOfPresentPRow*(2*numOfRows+1);i++){
				shuffList[i] = -1;
			}
			
			for(i = 0;i < numOfPresentPRow*(2*numOfRows+1);i++){
				if (doneTable[i] >=0){
					shuffList[j] = doneTable[i];
					j++;
				}
			}
			range = j;
			
			break;
	}
	return range; // Number of remaining stimulus sets(1,2,3,...)
}

- (void)shuffleTable:(short)range shuffleReps:(short)reps{
	
	int		lastMicrosecond;
	short	stim, index, shuffrep;
	long	temp;
    struct	timeval tv;
	
	gettimeofday(&tv, NULL);
    do {
        lastMicrosecond=tv.tv_usec;
        gettimeofday(&tv, NULL);
    } while (lastMicrosecond==tv.tv_usec);
 
	int seed=(int)tv.tv_sec<<20;
    seed+=tv.tv_usec;
    srand(seed);
	
	for (shuffrep = 0 ; shuffrep < reps; shuffrep++){
		for (stim = 0; stim < range; stim++){
			index = rand() % range;
			temp = shuffList[index];
			shuffList[index] = shuffList[stim];
			shuffList[stim] = temp;
		}
	}
}

- (void)getStimSpatial:(long)numOfStim;
{	
	short i, range, rangeCount = 0, tRange, tNumOfStim;
	long taskType, presentationSeq;
	
	taskType = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMTaskTypeKey];
	presentationSeq = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMPresentationSeqKey];
		
	for(i = 0;i < kMaxLength; i++){
		stimListAzi[i] = 0;
		stimListEle[i] = 0;
		stimListDir[i] = 0;
		stimListSpeed[i] = 0;
		stimListSFreq[i] = 0;
		stimListTFreq[i] = 0;
		stimStateSRF[i] = -1;
		doneList[i] = -1;
	}
	
	insideBlockNum = 0;	
				
	tRange = range = [self updateStimList];
	tNumOfStim = numOfStim;
	
	if (presentationSeq == 0) [self shuffleTable:range shuffleReps:10];
	
	if (numOfStim > range){
		while (tNumOfStim > tRange){
			for (i = 0; i<tRange; i++){
				if (taskType == kSpatialRFTask){
					stimListAzi[i+rangeCount] = spatialLocAzi[(shuffList[i] & 0x00f0)/16][shuffList[i] & 0x000f];
					stimListEle[i+rangeCount] = spatialLocEle[(shuffList[i] & 0x00f0)/16][shuffList[i] & 0x000f];
					stimListDir[i+rangeCount] = spatialDir[shuffList[i] & 0x000f];
					stimListSpeed[i + rangeCount] = spatialSpeedDPS[shuffList[i] & 0x000f];
					stimListSFreq[i+rangeCount] = spatialSFreq[shuffList[i] & 0x000f];
					stimListTFreq[i+rangeCount] = spatialTFreq[shuffList[i] & 0x000f];
				}
				else {
					stimListAzi[i+rangeCount] = spatialLocAzi[0][shuffList[i]];
					stimListEle[i+rangeCount] = spatialLocEle[0][shuffList[i]];
					stimListDir[i+rangeCount] = spatialDir[shuffList[i]];
					stimListSpeed[i + rangeCount] = spatialSpeedDPS[shuffList[i]];
					stimListSFreq[i+rangeCount] = spatialSFreq[shuffList[i]];
					stimListTFreq[i+rangeCount] = spatialTFreq[shuffList[i]];
				}
				stimStateSRF[i+rangeCount] = shuffList[i];

			}
			
			rangeCount = rangeCount + tRange;
			tNumOfStim = tNumOfStim - tRange;
			
			[self initDoneTable];
			
			blockFlag = YES;
			insideBlockNum++;
			
			tRange = [self updateStimList];
			
			if (presentationSeq == 0) [self shuffleTable:range shuffleReps:10];
		    
		}
																																																																										                                                                                                                                                                                                                                                                              
		for (i = 0; i < numOfStim-rangeCount ; i++){
			if(taskType == kSpatialRFTask){
				stimListAzi[i+rangeCount] = spatialLocAzi[(shuffList[i] & 0x00f0)/16][shuffList[i] & 0x000f];
				stimListEle[i+rangeCount] = spatialLocEle[(shuffList[i] & 0x00f0)/16][shuffList[i] & 0x000f];
				stimListDir[i+rangeCount] = spatialDir[shuffList[i] & 0x000f];
				stimListSpeed[i + rangeCount] = spatialSpeedDPS[shuffList[i] & 0x000f];
				stimListSFreq[i+rangeCount] = spatialSFreq[shuffList[i] & 0x000f];
				stimListTFreq[i+rangeCount] = spatialTFreq[shuffList[i] & 0x000f];
			}
			else{
				stimListAzi[i+rangeCount] = spatialLocAzi[0][shuffList[i]];
				stimListEle[i+rangeCount] = spatialLocEle[0][shuffList[i]];
				stimListDir[i+rangeCount] = spatialDir[shuffList[i]];
				stimListSpeed[i + rangeCount] = spatialSpeedDPS[shuffList[i]];
				stimListSFreq[i+rangeCount] = spatialSFreq[shuffList[i]];
				stimListTFreq[i+rangeCount] = spatialTFreq[shuffList[i]];
			}
			stimStateSRF[i+rangeCount] = shuffList[i];
			doneList[i] = shuffList[i];
		}
	}
	else {
		for (i = 0; i<numOfStim; i++){
			if(taskType == kSpatialRFTask){
				stimListAzi[i] = spatialLocAzi[(shuffList[i] & 0x00f0)/16][shuffList[i] & 0x000f];
				stimListEle[i] = spatialLocEle[(shuffList[i] & 0x00f0)/16][shuffList[i] & 0x000f];
				stimListDir[i] = spatialDir[shuffList[i] & 0x000f];
				stimListSpeed[i + rangeCount] = spatialSpeedDPS[shuffList[i] & 0x000f];
				stimListSFreq[i] = spatialSFreq[shuffList[i] & 0x000f];
				stimListTFreq[i] = spatialTFreq[shuffList[i] & 0x000f];
			}
			else{
				stimListAzi[i] = spatialLocAzi[0][shuffList[i]];
				stimListEle[i] = spatialLocEle[0][shuffList[i]];
				stimListDir[i] = spatialDir[shuffList[i]];
				stimListSpeed[i + rangeCount] = spatialSpeedDPS[shuffList[i]];
				stimListSFreq[i] = spatialSFreq[shuffList[i]];
				stimListTFreq[i] = spatialTFreq[shuffList[i]];
			}
			stimStateSRF[i] = shuffList[i];			
			doneList[i] = shuffList[i];
		}
		if (numOfStim == range){
			[self initDoneTable];
			blockFlag = YES;
			insideBlockNum++;

		}
	}
}

- (void)updateDoneTable {
	
	int i, j, k;
	long	taskType, numOfPresentPRow; 
	
	taskType = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMTaskTypeKey];
	numOfPresentPRow = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMNumOfPresentPRowKey];

	
	for(i = 0; i<kMaxLength;i++){

		if (doneList[i] < 0) break;
		if(taskType == kSpatialRFTask){
			j = doneList[i] & 0x000f;
			k = (doneList[i] & 0x00f0)/16;
			
			doneTable[j+k*numOfPresentPRow] = -1;
		}
		else{
			doneTable[doneList[i]] = -1;
		}
	}
	
	// Update the tempTable in case of fail or break	for (i = 0; i<kMaxLength;i++){
	for(i = 0; i<kMaxLength;i++){
		tempTable[i] = doneTable[i];
	}
}

- (void)recoverDoneTable{

	int i;
	
	for(i = 0; i<kMaxLength;i++){
		doneTable[i] = tempTable[i];
	}
}

- (void)countBlock{
	blocksNum = blocksNum + insideBlockNum;
}


- (double *)getSpatialAzi{
	return stimListAzi;
}

- (double *)getSpatialEle{
	return stimListEle;
}

- (double *)getSpatialDir;
{
	return stimListDir;
}

- (double *)getSpatialSFreq{
	return stimListSFreq;
}

- (double *)getSpatialSpeed{
	return stimListSpeed;
}

- (double *)getSpatialTFreq{
	return stimListTFreq;
}

- (long *)getStimState{
	return stimStateSRF;
}
		
- (BOOL)blockCheck{

	return blockFlag;
	
//	if (blockFlag) blockFlag = NO;
}

- (long)getBlocksNum{
	
	return blocksNum;
}

@end
