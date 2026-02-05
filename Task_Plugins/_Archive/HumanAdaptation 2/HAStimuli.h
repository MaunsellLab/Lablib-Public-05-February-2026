/*
HAStimuli.h
*/

//#import "HA.h"
#import "HAImageStim.h"
#import "HAStateSystem.h"
#import "HADigitalOut.h"

typedef struct {
	long  startTime;
	short type;
	short imageIndex;
	short categoryIndex;
	short aziIndex;
	short eleIndex;
	short sizeIndex;
	short directionIndex;
	short scrambleIndex;
	float aziDeg;
	float eleDeg;
	float sizeDeg;
	float directionDeg;
	long  endTime;
} Stimulation;

HADigitalOut	*digitalOut;

#define		kMaxImageStims			10
#define		kMaxImageTargets		4
	
@interface HAStimuli : NSObject {

@public
	HAImageStim				*imageStim;
//	HAImageStim				*nextImageStim;
	BOOL					imageDoneTable[kMaxImageStims][kMaxImageStims + 1];
	BOOL					lastImageDoneTable[kMaxImageStims][kMaxImageStims + 1];
@protected
	double					contrast;
	DisplayParam			display;
	long					durationMS;
	long					imageStimType;
	float					fixSizePix;
	LLFixTarget				*fixSpot;
	BOOL					fixSpotOn;
	NSMutableArray			*testImageStimObjects;
	NSMutableArray			*controlImageStimObjects;
	NSMutableArray			*imageTargetObjects;
	NSMutableArray			*categoryObjects;
	NSMutableArray			*testImageObjects;
	NSMutableArray			*controlImageObjects;
	NSMutableArray			*targetObjects;
	NSArray					*fixTargets;
	LLIntervalMonitor 		*monitor;
	//BOOL					stimulusOn;
	NSAttributedString		*stringText;
	long					imageTrialsDone;
	BOOL					mouseButtonDown;
	BOOL					mouseButtonUp;
	BOOL					targetPresented;
	long					lastImageTrialsDone;
//	short					imageIndex;
	long					stimIndex1;
	long					stimIndex2;
	long					afterTestIndex;
//	float					imageAziDeg;
//	float					imageSizeDeg;
//	NSPoint					currentImageStimPosDeg;
	Stimulation				currentStimParams;
	BOOL					testOne;
	NSString				*nextFile;
}

- (DisplayParam *)displayParameters;
- (void)doStimulusPresentation;
- (void)erase;
- (LLIntervalMonitor *)monitor;
- (void)getStimDuration:(long)stimDurationMS type:(long)stimType;
- (void)setFixSpot:(BOOL)state;
- (void)getTestImages;
- (void)getControlImages;
- (void)getImageTarget;
- (void)getBitMap:(NSString*)filePath;
- (void)getGrayscaledImages;
- (void)getScrambledImages;
- (Stimulation )getStimParams;
- (void)selectTestImages;
- (void)selectControlImages;
- (void)selectImageTarget;
- (void)resetImageDoneTable;
- (void)backupImageDoneTable;
- (void)recoverImageDoneTable;
//- (void)resetTargetDoneTable;
//- (void)backupTargetDoneTable;
//- (void)recoverTargetDoneTable;
- (void)removeImages;
- (void)removeControlImages;
- (void)removeTargetImages;
- (void)removeTestImages;
- (void)requestControlImagesReset;
- (void)requestTargetImagesReset;
- (void)requestTestImagesReset;
//- (short)validImageStimCount;
- (BOOL)responseButtonDown;
- (void)saveImageStimName;
- (void)saveImageTargetName;
- (void)scrambleImage:(NSString*)filePath;
- (void)setLeftButtonDown;
- (void)setRightButtonDown;
//- (void)storeNames;
//- (void)storeStimParams;
- (BOOL)targetPresented;

@end
