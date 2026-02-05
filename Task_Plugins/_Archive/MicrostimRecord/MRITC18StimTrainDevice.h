//
//  MRITC18StimTrainDevice.h
//  Lablib
//
//  Created by John Maunsell on Mon Jun 09 2003.
//  Copyright (c) 2009. All rights reserved.
//

//#import <Lablib/LLStimTrainDevice.h>
#import <LablibITC18/LLITC18DataDevice.h>

#define kLLITC18DAVoltageRangeV		10.24				// here, for external projects

@interface MRITC18StimTrainDevice:NSObject {
//	@interface MRITC18StimTrainDevice:NSObject <LLStimTrainDevice>  {

@private
    BOOL 				dataEnabled;
    NSLock				*deviceLock;
	unsigned short		digitalInputWord;
	unsigned short		digitalOutputWord;
	long				FIFOSize;
	BOOL				justStartedITC18;
	long				instrPerDigitalInput;
	BOOL				instructionsLoaded;
	Ptr					itc;
	BOOL				itcExists;
	long				ITCTicksPerInstruction;
    double 				nextSpikeTimeS;
	long				numInstr;
	int					*pInstructions;
	short				*pSamples;
	long				sampleCounter;
    double 				samplePeriodMS;
	double				sequenceStartTimeS;
	LLITC18DataDevice	*stimDevice;
	BOOL				USB18;
}

- (void)digitalOutputBits:(unsigned short)bits;
- (void)digitalOutputBitsOff:(unsigned short)bits;
- (void)digitalOutputBitsOn:(unsigned short)bits;
- (unsigned short)digitalInputValues;
- (id)initUsingDataDeviceController:(LLDataDeviceController *)dataController;
- (BOOL)outputEvent:(long)event withData:(long)data;
- (BOOL)setTrainParameters:(StimTrainData *)pTrain;
- (void)stimulate;

@end
