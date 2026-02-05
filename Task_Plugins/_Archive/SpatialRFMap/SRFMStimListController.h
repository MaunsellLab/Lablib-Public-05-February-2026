//
//  SRFMStimListController.h
//  SpatialRFMap
//
//  Created by Joonyeol Lee on 7/18/05.
//  Copyright 2005 __MyCompanyName__. All rights reserved.
//

#define		kMaxRows		5
#define		kMaxRowsNum		16
#define		kMaxLength		100

@interface SRFMStimListController : NSObject {

@protected
	BOOL					blockFlag;
	long					blocksNum;
	long					doneList[kMaxLength];
	long					doneTable[kMaxLength];
	long					insideBlockNum;
	long					shuffList[kMaxLength];
	double					spatialDir[kMaxRowsNum];
	double					spatialSFreq[kMaxRowsNum];
	double					spatialTFreq[kMaxRowsNum];
	double					spatialLocAzi[kMaxRows][kMaxRowsNum];
	double					spatialLocEle[kMaxRows][kMaxRowsNum];
	double					spatialSpeedDPS[kMaxRowsNum];
	double					stimListAzi[kMaxLength];
	double					stimListEle[kMaxLength];
	double					stimListDir[kMaxLength];
	double					stimListSFreq[kMaxLength];
	double					stimListSpeed[kMaxLength];
	double					stimListTFreq[kMaxLength];
	long					stimStateSRF[kMaxLength];
	long					tempTable[kMaxLength];
	
}
- (void)initVar;
- (void)initDoneTable;
- (short)updateStimList;
- (void)shuffleTable:(short)range shuffleReps:(short)reps;
- (void)getStimSpatial:(long)numOfStim;
- (double *)getSpatialAzi;
- (double *)getSpatialEle;
- (double *)getSpatialDir;
- (double *)getSpatialSFreq;
- (double *)getSpatialSpeed;
- (double *)getSpatialTFreq;
- (long *)getStimState;
- (void)updateDoneTable;
- (void)recoverDoneTable;
- (void)countBlock;
- (BOOL)blockCheck;
- (long)getBlocksNum;

@end

