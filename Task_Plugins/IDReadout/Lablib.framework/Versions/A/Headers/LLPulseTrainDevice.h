/*
 *  LLPulseTrainDevice.h
 *  Lablib
 *  
 *  Protocol specifying required methods for a pulse train object
 *
 *  Created by John Maunsell on Aug 29 2008
 *  Copyright 2008-2023. All rights reserved.
 *
 */

@import AppKit;

#define kMaxChannels        16
typedef NS_ENUM(long, PulseTypes) {kVoltagePulses = 0, kCurrentPulses, kMWPulses, kPulseTypes};

typedef struct {
    PulseTypes  pulseType;
    float   amplitude;                    // amplitude in uA, V or mW.
    long    DAChannel;
    BOOL    doPulseMarkers;
    BOOL    doGate;
    long    durationMS;
    float   frequencyHZ;
    float   fullRangeV;
    long    gateBit;
    long    gatePorchMS;                // time that gates leads and trails stimulus
    BOOL    pulseBiphasic;
    long    pulseMarkerBit;
    long    pulseWidthUS;
    float   UAPerV;
} PulseTrainData;

@protocol LLPulseTrainDevice <NSObject>

@property (readonly) BOOL samplesReady;
@property (readonly) float samplePeriodUS;
- (BOOL)setTrainArray:(NSArray *)trainArray;
- (BOOL)setTrainParameters:(PulseTrainData *)pTrain;
- (void)stimulate;

@end
