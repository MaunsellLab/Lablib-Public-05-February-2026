//
// LabJackU6DataDevice.h 
// Lablib
//
// Copyright 2016 All rights reserved.
//
#import <Lablib/LLDataDevice.h>
#import "LabJackUSB.h"
#import "LabJackU6Monitor.h"

typedef NS_ENUM(unsigned int, LabJackU6Channel) {kRXChannel = 0, kRYChannel, kRPChannel, kLXChannel, kLYChannel, kLPChannel, kLabJackU6Channels};

@interface LabJackU6DataDevice : LLDataDevice {

    unsigned long           digitalOutputBits;
    BOOL                    doingDealloc;
    double                  nextSampleTimeS;
    HANDLE                  ljHandle;
    double                  LabJackU6SamplePeriodS;
    double                  sampleTimeS;
    double                  monitorStartTimeS;
    double                  lastReadDataTimeS;
    long                    laserTrigger;
    BOOL                    lever1;
    BOOL                    lever2;
    long                    lever1Solenoid;
    long                    lever2Solenoid;
    BOOL                    justStartedLabJackU6;
    long                    pulseOn;
    long                    pulseDuration;
    NSMutableArray          *AIData;
    BOOL                    shouldKillPolling;
    long                    strobedDigitalWord;
    NSMutableData           *lXData, *lYData, *lPData;
    NSMutableData           *rXData, *rYData, *rPData;
    NSLock                  *dataLock;
    NSLock                  *deviceLock;
    NSThread                *pollThread;
    LabJackU6Monitor        *monitor;
    LabJackU6MonitorValues  values;
}

- (BOOL)readLeverDI:(BOOL *)outLever1 lever2:(BOOL *)outLever2;
- (BOOL)ljU6WriteDO:(long)channel state:(long)state;
- (float)AIPeriodMSForChannel:(long)channel;
- (BOOL)setAIPeriodMS:(float)newPeriodMS channel:(long)channel;

@end

