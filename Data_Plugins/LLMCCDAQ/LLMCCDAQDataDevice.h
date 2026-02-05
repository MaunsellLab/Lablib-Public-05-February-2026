//
// LLMCCDAQDataDevice.h 
// Lablib
//
// Copyright 2021-2026 All rights reserved.
//

#import <Lablib/LLDataDevice.h>
#import <Lablib/LLPowerCalibrator.h>
#import <Lablib/LLVisualStimController.h>
#import "LLMCCDAQMonitor.h"
#import "uldaq.h"

#define kMaxMCCDevices      10
#define kNumAIChannels      16
#define kNumAsyncDIOPorts   3
#define kNumDIBits          16
#define kNumSyncDIOPorts    2

@interface LLMCCDAQDataDevice : LLDataDevice  {
}

@property (readonly) LLMCCDAQMonitor *monitor;
@property IBOutlet NSWindow *settingsWindow;

- (instancetype)init NS_UNAVAILABLE;

@end
