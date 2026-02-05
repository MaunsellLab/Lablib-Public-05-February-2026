/*
 *  MS.h
 *  Experiment
 *
 *  Created by John Maunsell on Sat Feb 01 2003.
 *  Copyright (c) 2005. All rights reserved.
 *
 */

#import "MSStimuli.h"

//#ifdef MAIN
//#define EXTERN
//#else
//#define EXTERN	extern 
//#endif

// The following should be changed to be unique for each application

enum {kLeverChannel = 0, kVBLChannel, kFirstSpikeChannel};
enum {kFirstInterval = 0, kSecondInterval};
enum {kTiltAngleFirst = 0, kTiltAngleSecond};
enum {kLeverMatch = 0, kLeverNonMatch};
enum {kEOTLeverNotReleased = kEOTTypes, kEOTLeverEarly, kEOTLeverBroke, kEOTTypesTotal};// i swapped leverBroke and LeverNotReleased

//enum {kEOTCorrect = 0, kEOTWrong, kEOTFailed, kEOTBroke, kEOTIgnored, kEOTQuit, kEOTTypes};  


enum {kVisualStimulus = 0, kElectricalStimulus, kStimTypes};

#define 	kLeverBit				(0x0001 << kLeverChannel)
#define		kRewardBit				0x0001
#define		kSpikeChannels			2						// One channels spikes, one channel stim pulses
#define		kSamplePeriodMS			5
#define		kSamplePeriodS			(kSamplePeriodMS / 1000.0)
#define		kTimestampTickMS		1

#define		kLeverSamplePeriodMS	50
#define		kLeverSamplePeriodS		(kSamplePeriodMS / 1000.0)

#define 	kMaxLevels				16
#define		kMaxHists				16
#define 	kMaxSOAs				16
#define 	kMaxTilts				2
#define 	kMaxBlocks				100


typedef struct {
	long	SOARawCount;        //number of SOAs without any further math (NOT considering +/- or addZero)
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value
	float   factor;				// factor between values
	float	minimumSOA;			//sma added
	float	maximumSOA;			//sma added
	float	linearSOASpacing;  //sma added
	float	logSOASpacing;		//sma added
} StimParams;

typedef struct {
	long	SOACount;				// number of active SOAs
	long	SOAValuesMS[kMaxSOAs];	// actual SOA values
	long    useZeroLong; //whether zero is used or not
} SOADesc;

typedef struct {
	long	tiltsUsed;
	long	conditionsPerBlock;
	long	repetitionsPerBlock;
	long	blockLimit;
	long	blocksDone;
	long    trialsInBlockDone; //moved from trial structure
	long	totalTrialsDone; //moved from trial structure
//	long    sessionTrialsdone; // added for recording so that when I reset, it resets
	long	myBlocksDone; //moved from trial structure, and renamed to myBlocksDone, not to get mixed with pre-existing blocksDone
	long	totalTrialsInAllBlocks;
	long	trialsPerBlock;
	long	SOACount;
	long	arrayLength;
	long	oldTruncatedArray[2*kMaxSOAs];
	long	newTruncatedArray[2*kMaxSOAs];
	long	conditionsArray[2*kMaxSOAs];
	long	blockList[kMaxSOAs][kMaxTilts][kMaxBlocks];
	float	tiltArray[2];
	float	linearSOAInterval;
	float	logSOAInterval;
} Parameters;


typedef struct {
	float	stimRadiusDeg;
	float	distDeg;
	float	stimCenterAzimuthDeg;
	float	stimCenterElevDeg;
	float	stimTiltDeg;
	float	stimColWhiteFract;
	float	stimColDimBackGroundFract;
	float	stimColGreenFract;
	float	stimColDimGreenFract;
	long	usePiFourthRotatedStimulusPair;
} StimDesc;

typedef struct {
	long	blockLimit;
	long	repetitionsPerBlock;
	long	rewardJitterPC;
	float	rewardFactor;
	long	rewardMS;
	long	intertrialMS;
	long	acquireMS;
	long	fixGraceMS;
	long	breakPunishMS;
	long	leverTooFastMS;
	long	leverAcquireMS;
	long	leverBreakPunishMS;
	long	leverReleaseTimeWindowMS;
	float	fixSpotSizeDeg;
	float	fixWindowWidthDeg;
	long	nontargetContrastPC;
	long	colorCuePC;
	long    SOAMinMS;
	long    SOAMaxMS;
} BlockDesc;

BOOL fixated;
BOOL hadLeverDown;
BOOL leverisDownFlag;
BOOL eraseFP; //sma added for training, 071511
BOOL ignoresLever;

extern  StimParams  stimParams; //sma added on 02/09/09 
extern SOADesc SOADescription;// 11 feb 09


#ifndef	NoGlobals

extern Parameters myParameters;
//extern SOADesc SOADescription; 
extern StimDesc stimDesc;
extern BlockDesc blockDesc;


// Behavior settings dialog
extern NSString *MSAcquireMSKey;
extern NSString *MSBlankScreenKey;
extern NSString *MSBlockLimitKey;
extern NSString *MSBreakPunishMSKey;
extern NSString *MSCountBreakKey;
extern NSString *MSColorCuePCKey;
extern NSString *MSFixateKey;
extern NSString *MSFixGraceMSKey;
extern NSString *MSFixSpotSizeDegKey;
extern NSString *MSFixWindowWidthDegKey;
extern NSString *MSIntertrialMSKey;
extern NSString *MSNontargetContrastPCKey;
extern NSString *MSRepetitionsPerBlockKey; //sma added
extern NSString *MSRespSpotSizeDegKey;
extern NSString *MSRespTimeMSKey;
extern NSString *MSRespWindowWidthDegKey;
extern NSString *MSRespWindow0AziKey;
extern NSString *MSRespWindow0EleKey;
extern NSString *MSRespWindow1AziKey;
extern NSString *MSRespWindow1EleKey;
extern NSString *MSRewardFactorKey;
extern NSString *MSRewardJitterPCKey;
extern NSString *MSRewardMSKey;
extern NSString *MSSaccadeTimeMSKey;
extern NSString *MSDoSoundsKey;
extern NSString *MSTooFastMSKey;
extern NSString *MSTriesKey;

// Stimulus settings dialog

extern NSString *MSGapMSKey;
extern NSString *MSIntervalMSKey;
extern NSString *MSPostintervalMSKey;
extern NSString *MSPreintervalMSKey;
extern NSString *MSMaxPreintervalJitterMSKey;

extern NSString *MSMaxFirstGreenOnJitterMSKey;
extern NSString *MSLeverTarget1DurMSKey;
extern NSString *MSLeverTarget2DurMSKey;

extern NSString *MSSecondPairOnDurMSKey;
extern NSString *MSMaxSecondPairOnJitterMSKey;

extern NSString *MSSOARawCountKey;
extern NSString *MSSOAMaxMSKey;
extern NSString *MSSOAMinMSKey;
extern NSString *MSSOASpacingTypeKey;
extern NSString *MSSOAUseZeroKey;

extern NSString *MSAzimuthDegKey;
extern NSString *MSElevationDegKey;
extern NSString *MSKdlPhiDegKey;
extern NSString *MSKdlThetaDegKey;
extern NSString *MSDirectionDegKey;
extern NSString *MSDistDegKey;
extern NSString *MSRadiusDegKey;
extern NSString *MSSigmaDegKey;
extern NSString *MSSpatialFreqCPDKey;
extern NSString *MSSpatialPhaseDegKey;
extern NSString *MSStimCenterAzimuthDegKey;
extern NSString *MSStimCenterElevDegKey;

extern NSString *MSStimColWhiteFractKey;
extern NSString *MSStimColDimBackGroundFractKey;
extern NSString *MSStimColGreenFractKey;
extern NSString *MSStimColDimGreenFractKey;

extern NSString *MSGrayBackGroundFractKey;

extern NSString *MSStimRadiusDegKey;
extern NSString *MSStimTiltDegKey;
extern NSString *MSTemporalFreqHzKey;

//order of stimuli

extern NSString *MSLeverRequiredKey;
extern NSString *MSTiltAnglePairFirstKey;
extern NSString *MSTiltAnglePairSecondKey;
extern NSString *MSTiltAnglePairFirstOrSecondKey;


extern NSString *MSPostResponseFixPointHoldMSKey;
extern NSString *MSPostRewardFixPointOnMSKey;

//lever specific behaviour timings 

extern NSString *MSLeverTooFastMSKey;
extern NSString *MSLeverAcquireMSKey;
extern NSString *MSLeverBreakPunishMSKey;
extern NSString *MSLeverReleaseTimeWindowMSKey;

//match vs non-match lever response stimulus

extern NSString *MSLeverMatchResponseKey;
extern NSString *MSLeverNonMatchResponseKey;
extern NSString *MSLeverRandomResponseKey;

extern NSString *MSUsePiFourthRotatedStimulusPairKey;
extern NSString *MSRandomFirstMatchOrSecondNonMatchKey;

extern NSString *MSContrastFactorKey;
extern NSString *MSContrastsKey;
extern NSString *MSMaxContrastKey;

extern NSString *MSCurrentsKey;
extern NSString *MSCurrentFactorKey;
extern NSString *MSDAChannelKey;
extern NSString *MSFrequencyHzKey;
extern NSString *MSGateBitKey;
extern NSString *MSDoGateKey;
extern NSString *MSPulseWidthUSKey;
extern NSString *MSMarkerPulseBitKey;
extern NSString *MSDoMarkerPulsesKey;
extern NSString *MSMaxCurrentKey;
extern NSString *MSUAPerVKey;

NSSound							*sound200Hz100msSq;
NSSound							*sound200Hz200msSq;
NSSound							*sound200Hz300msSq;
NSSound							*sound200Hz400msSq;
NSSound							*sound200Hz500msSq;
BOOL							resetFlag;
LLScheduleController			*scheduler;
id<LLStimTrainDevice>			stimTrainDevice;			// Device for electrical stimulation 
MSStimuli						*stimuli;
LLTrialBlock					*trialBlock;
long							stimType;
BOOL							brokeDuringStim;

#endif

//#import "TOJ.h"

@class	TOJ;

//LLTaskPlugIn					*task;// JHRM commented on 06/30/2008 and added the following line
TOJ					*task;


