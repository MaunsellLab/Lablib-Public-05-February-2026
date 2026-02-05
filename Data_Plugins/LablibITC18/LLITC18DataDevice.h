//
// LLITC18DataDevice.h
// Lablib
//
// Copyright 2005-2026. All rights reserved.
//

#import <Lablib/LLDataDevice.h>
#import "LLITCMonitor.h"

#define kMaxInstructions            12
#define kMinSampleBuffer            8192

@interface LLITC18DataDevice : LLDataDevice {

    NSLock              *deviceLock;
    long                deviceNum;
    unsigned long       digitalOutputWord;
    BOOL                justStartedITC18;
    int                 instructions[kMaxInstructions];
    double              ITCSamplePeriodS;
    long                ITCTicksPerInstruction;
    double              lastReadDataTimeS;
    LLITCMonitor        *monitor;
    double              monitorStartTimeS;
    double              nextSampleTimeS[kLLITC18ADChannels];
    long                numInstructions;
    short               *samples;
    NSLock              *sampleLock;
    double              sampleTimeS;
    unsigned short      timestampActiveBits;
    NSLock              *timestampLock;
    double              timestampTickS[kLLITC18DigitalBits];
    NSArray             *topLevelObjects;
    BOOL                USB18;
    ITCMonitorValues    values;

    IBOutlet NSWindow     *settingsWindow;
}

@property Ptr itc;
@property (readonly, strong) id<LLMonitor> monitor;

- (IBAction)ok:(id)sender;

- (void)allocateSampleBuffer:(short **)ppBuffer size:(long)sizeInShorts;
- (void)closeITC18;
- (instancetype)initWithDevice:(long)deviceNum;
- (Ptr)itc NS_RETURNS_INNER_POINTER;
- (void)loadInstructions;
- (BOOL)openITC18:(long)deviceNum;
- (void)readData;

@end
