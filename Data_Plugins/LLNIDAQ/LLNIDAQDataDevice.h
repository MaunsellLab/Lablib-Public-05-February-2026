//
// LLNIDAQDataDevice.h 
// Lablib
//
// Copyright 2020-2025 All rights reserved.
//

#import "LLNIDAQDataDevice.h"
#import "LLNIDAQMonitor.h"
#import <Lablib/LLDataDevice.h>
#import <Lablib/LLSockets.h>

@interface LLNIDAQDataDevice : LLDataDevice {

    double                  monitorStartTimeS;
    NSThread                *pollThread;
    LLNIDAQMonitorValues    values;
}

@property (readonly) LLNIDAQMonitor *monitor;
@property IBOutlet NSWindow *settingsWindow;


- (instancetype)init NS_UNAVAILABLE;

@end
