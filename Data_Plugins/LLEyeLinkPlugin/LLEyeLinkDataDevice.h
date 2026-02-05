//
// LLEyeLinkDataDevice.h 
// Lablib
//
// Copyright 2005-2011 All rights reserved.
//
#import <Lablib/LLDataDevice.h>
#import "LLEyeLinkMonitor.h"

typedef NS_ENUM(unsigned int, EyeLinkChannel) {kRXChannel = 0, kRYChannel, kRPChannel,
                                            kLXChannel, kLYChannel, kLPChannel, kEyeLinkChannels};

@interface LLEyeLinkDataDevice : LLDataDevice {

    double                  monitorStartTimeS;
    NSMutableData           *AIData[kEyeLinkChannels];
    NSMutableData           *lXData, *lYData, *lPData;
    NSMutableData           *rXData, *rYData, *rPData;
    NSLock                  *dataLock;
    NSLock                  *deviceLock;
    NSThread                *pollThread;
    LLEyeLinkMonitor        *monitor;
    EyeLinkMonitorValues    values;
}

@end
