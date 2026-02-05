//
// LLITC18PulseTrainDevice.h
// Lablib
//
// Copyright 2008-2026. All rights reserved.
//

#import <Lablib/LLPulseTrainDevice.h>
#import <Lablib/LLDataDevice.h>
#import "LLITC18DataDevice.h"
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wstrict-prototypes"
#import <ITC/Itcmm.h>
#import <ITC/ITC18.h>
#pragma clang diagnostic pop

@interface LLITC18PulseTrainDevice : NSObject <LLPulseTrainDevice>  {
}

- (void)close;
- (void)digitalOutputBits:(unsigned long)bits;
- (void)digitalOutputBitsOff:(unsigned short)bits;
- (void)digitalOutputBitsOn:(unsigned short)bits;
- (void)doInitializationWithDevice:(long)numDevice;
- (instancetype)initWithDevice:(long)numDevice;
- (instancetype)initWithDataDevice:(LLDataDevice *)theDataDevice;
- (BOOL)makeInstructionsFromTrainData:(PulseTrainData *)pTrain channels:(long)channels;
- (BOOL)open:(long)numDevice;
- (BOOL)outputDigitalEvent:(long)event withData:(long)data;

@end
