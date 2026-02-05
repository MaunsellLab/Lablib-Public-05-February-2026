//
// LLPulseTrain.h
// Lablib
//
// Copyright 2008-2026. All rights reserved.
//

#import <Lablib/LLPulseTrainDevice.h>

extern NSString *LLPTPulseTypeKey;
extern NSString *LLPTAmplitudeKey;
extern NSString *LLPTDurationMSKey;
extern NSString *LLPTFrequencyHzKey;
extern NSString *LLPTPulseBiphasicKey;
extern NSString *LLPTPulseTypeKey;
extern NSString *LLPTPulseWidthUSKey;
extern NSString *LLPTVoltageRangeKey;
extern NSString *LLPTDAChannelKey;
extern NSString *LLPTMarkPulseBitKey;
extern NSString *LLPTMarkerPulsesKey;
extern NSString *LLPTUAPerVKey;

@interface LLPulseTrain : NSWindowController {

    PulseTrainData    pulseTrain;
}

@property (readonly) PulseTrainData *trainData;

@end
