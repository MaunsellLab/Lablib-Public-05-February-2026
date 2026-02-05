//
// LLEyeLinkDataDevice.m
// Lablib
//
// Copyright 2007-2026 All rights reserved.
//
// October 14, 2021, merged in start/stopDevice control for Rig 1

@import AppKit;
#import <eyelink_core/eyelink.h>
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wstrict-prototypes"
#import <eyelink_core/core_expt.h>
#pragma clang diagnostic pop
#import <Lablib/LLPluginController.h>
#import <Lablib/LLSystemUtil.h>
#import "LLEyeLinkDataDevice.h"

#define kUseEyeLinkKey          @"KNUseEyeLink"
#define kEyeLinkSamplePeriodMS  2.0

@implementation LLEyeLinkDataDevice

volatile int shouldKillThread = 0;
BOOL firstTrialSample;
long firstSampleTime, lastSampleTime;
long trialStartTimeMS, trialStopTimeMS;

void handler(int signal) {
    stop_recording();
    printf("received signal: %d\n",signal);
    [[NSApplication sharedApplication] terminate:nil];
}

- (void)dealloc;
{
    if (!self.devicePresent) {
        return;
    }
    if (eyelink_is_connected()) {
        set_offline_mode();                     // place EyeLink tracker in off-line (idle) mode
        eyecmd_printf("close_data_file");       // close data file
        eyelink_close(1);                       // disconnect from tracker
    }
    close_eyelink_system();                     // shut down system (MUST do before exiting)
}

- (NSArray *)deviceAIData;
{
    // copy pointers to the sample data and create new data buffers to continue sampling
    [dataLock lock];
    NSArray *sampleArray = @[lXData, lYData, lPData, rXData, rYData, rPData];    // get the data buffers
    lXData = [[NSMutableData alloc] init];
    lYData = [[NSMutableData alloc] init];
    lPData = [[NSMutableData alloc] init];
    rXData = [[NSMutableData alloc] init];
    rYData = [[NSMutableData alloc] init];
    rPData = [[NSMutableData alloc] init];
    [dataLock unlock];
    return sampleArray;
}

- (void)disableData;
{
    if (self.devicePresent && self.deviceEnabled && self.dataEnabled) {
        values.sequences = 1;
        values.cumulativeTimeMS = ([LLSystemUtil getTimeS] - monitorStartTimeS) * 1000.0;
        // Generally, the EyeLink queue fills slowly, so we wait until all samples are collected
        trialStopTimeMS = eyelink_tracker_msec();
        while (trialStopTimeMS - lastSampleTime >= [[self.AIPeriodMS objectAtIndex:0] floatValue]) {}
        [monitor sequenceValues:values];
    }
    self.dataEnabled = NO;
}

- (void)disableDevice;
{
    if (!self.devicePresent || self.enabledAIChannels == 0) {
        return;
    }
    if (self.dataEnabled) {
        NSLog(@"EyeLink: disableDevice called while data enabled");
        [self disableData];
    }
    if (self.deviceEnabled) {                                     // Disable the device
        stop_recording();
        self.deviceEnabled = NO;
        shouldKillThread = YES;
        while (pollThread != nil) {
            usleep(100);
        }
    }
}

- (void)enableData;
{
    if (!self.devicePresent || !self.deviceEnabled) {
        return;
    }
    if (!self.dataEnabled) {                                   // toggle from off to on
        [deviceLock lock];
        start_recording(0,0,1,0);                               // tell device to start recording
        [monitor initValues:&values];
        values.AIPeriodMS = kEyeLinkSamplePeriodMS;
        monitorStartTimeS = [LLSystemUtil getTimeS];
        [monitor initValues:&values];
        trialStopTimeMS = -1;
        firstTrialSample = YES;
        self.dataEnabled = YES;
        if (self.devicePresent && self.enabledAIChannels > 0) {
            self.deviceEnabled = YES;
        }
        [deviceLock unlock];
    }
}

- (void)enableDevice;
{
    if (!self.devicePresent || self.enabledAIChannels == 0) {
        return;
    }
    if (!self.deviceEnabled) {              // Enable the device
        self.deviceEnabled = YES;
        signal(SIGKILL, handler);
        signal(SIGQUIT, handler);
        signal(SIGILL, handler);
        signal(SIGABRT, handler);
        signal(SIGSEGV, handler);
        signal(SIGTERM, handler);
        if (pollThread == nil) {
            shouldKillThread = NO;
            [NSThread detachNewThreadSelector:@selector(pollSamples) toTarget:self withObject:nil];
        }
    }
}

// If the link to the EyeLink computer is not working, check that the IP address for the Mac port that connects to
// the EyeLink has been set to Manual and 100.1.1.2 and subnet mask 255.255.255.0
- (instancetype)init;
{
    if (![[NSUserDefaults standardUserDefaults] boolForKey:kUseEyeLinkKey]) {
        return nil;
    }
    if ((self = [super init]) == nil) {
        return nil;
    }
    lXData = [[NSMutableData alloc] init];
    lYData = [[NSMutableData alloc] init];
    lPData = [[NSMutableData alloc] init];
    rXData = [[NSMutableData alloc] init];
    rYData = [[NSMutableData alloc] init];
    rPData = [[NSMutableData alloc] init];
    pollThread = nil;
    self.name = @"EyeLink";
    self.services = kAIScan;
    dataLock = [[NSLock alloc] init];
    deviceLock = [[NSLock alloc] init];

// The NSMutableArry AIPeriodMS contains one entry for each possible channel.  We initialize it for 6
// (X, Y, and P for left and right eyes).  Default to 500 Hz (2 ms) sampling.
        
    self.numDeviceAIChannels = kEyeLinkChannels;
    [self initDataAndDefaultAIPeriodMS:2.0 defaultDIMS:1.0 defaultAOPeriodMS:0.1];
    monitor = [[LLEyeLinkMonitor alloc] initWithID:@"EyeLink" description:@"EyeLink Eye Monitor"];
    
    // EyeLink puts up an annoying message if we fail to open because the tracker doesn't exist.  To prevent this
    // we ask for the number of trackers on the network.
    
    int result;
    if ((result = open_eyelink_connection(0)) != 0) {               // we always take the first tracker
        NSLog(@"LLEyeLinkPlugin: EyeLink failed to connect (%d)", result);
        result = open_eyelink_connection(0);
        if (result != 0) {
            NSLog(@"LLEyeLinkPlugin: EyeLink failed to connect (%d)", result);
            return self;
        }
    }
    
    // We've successfully connected, finish initialization
    stop_recording();                           // make sure we're stopped
    if (start_recording(0, 0, 1, 1) != 0) {
        NSLog(@"LLEyeLinkPlugin: EyeLink failed to respond to record request");
        return self;
    }
    self.devicePresent = YES;
    stop_recording();
    NSLog(@"LLEyeLinkPlugin: EyeLink initialized");
    return self;
}

- (id <LLMonitor>)monitor;
{
    return monitor;
}

- (float)AIPeriodMSForChannel:(long)channel;
{
    if (channel >= self.AIPeriodMS.count) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLEyeLinkDataDevice" informativeText:[NSString stringWithFormat:
               @"Requested sample period %ld of %lu for device %@",
               channel, (unsigned long)self.AIPeriodMS.count, [self name]] terminateAfter:YES];
    }
    return [self.AIPeriodMS[channel] floatValue];
}

- (void)pollSamples
{
    short sample = 0;
    ISAMPLE oldSample, newSample;

    @autoreleasepool {
        oldSample.time = 0;
        pollThread = [NSThread currentThread];
        while (YES) {
            if (shouldKillThread) {
                pollThread = nil;
                [NSThread exit];
            }
            while (eyelink_get_sample(&newSample)) {
                if (newSample.time != oldSample.time) {
                    [dataLock lock];
                    if (firstTrialSample) {
                        firstSampleTime = newSample.time;
                        firstTrialSample = NO;
                    }
                    // At trial end, if pollSamples does not return fast enough, occasionaly an extra sample beyond
                    // trialStopTimeMS is fetched. This prevents this.
                    if (trialStopTimeMS < 0 ||
                                trialStopTimeMS - newSample.time >= [[self.AIPeriodMS objectAtIndex:0] floatValue]) {
                        sample = newSample.gx[RIGHT_EYE];
                        [rXData appendBytes:&sample length:sizeof(sample)];
                        sample = -newSample.gy[RIGHT_EYE];
                        [rYData appendBytes:&sample length:sizeof(sample)];
                        sample = newSample.pa[RIGHT_EYE];
                        [rPData appendBytes:&sample length:sizeof(sample)];
                        sample = newSample.gx[LEFT_EYE];
                        [lXData appendBytes:&sample length:sizeof(sample)];
                        sample = -newSample.gy[LEFT_EYE];
                        [lYData appendBytes:&sample length:sizeof(sample)];
                        sample = newSample.pa[LEFT_EYE];
                        [lPData appendBytes:&sample length:sizeof(sample)];
                        values.samples++;
                    }
                    lastSampleTime = newSample.time;
                    oldSample = newSample;
                    [dataLock unlock];
                }
            }
            usleep(10000);                                        // sleep 10 ms
        }
    }
}

- (BOOL)setAIPeriodMS:(float)newPeriodMS channel:(long)channel;
{
    if (channel >= self.AIPeriodMS.count) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLEyeLinkDataDevice" informativeText:[NSString stringWithFormat:
                   @"Attempt to set sample period %ld of %lu for device %@",
                   channel, (unsigned long)self.AIPeriodMS.count, [self name]] terminateAfter:YES];
    }
    self.AIPeriodMS[channel] = @(newPeriodMS);
    return YES;
}

- (void)startDevice;
{
    if (self.devicePresent && check_recording() != 0) {
        [deviceLock lock];
        start_recording(0,0,1,0);               // start recording: link, not file, samples, no events
        self.deviceStarted = YES;
        [deviceLock unlock];
    }
}

- (void)stopDevice;
{
    if (self.devicePresent && check_recording() == 0) {
        [deviceLock lock];
        stop_recording();
        self.deviceStarted = NO;
        [deviceLock unlock];
    }
}

@end
