//
// LLMouseDataDevice.m
// Lablib
//
// Copyright 2005-2026. All rights reserved.
//
// This device needs information about the state of the mouse buttons and the mouse location to work.
// It would be very difficult for it to pick up mouse events in a natural way, because it has no views
// of its own, and is miles away from the event stream.  For this reason, it has to depend on its
// owner (in the generic sense of the word "owner") to pass it information about the state of the 
// mouse buttons (it can get information about the location from NSEvent, but there is no Cocoa 
// equivalent of the old Carbon Button().   This should be done with setMouseState (which has been
// configured to permit information about multiple buttons, but we are only looking for the left
// mouse button here. NB that when the mouse is clicked over a button, that button absorbs the mouse
// up event, so it will not register in the event stream. The mouse down will be seen.

#import "LLMouseDataDevice.h"
#import <Lablib/LLSystemUtil.h>
#import "LLMouseDataSettings.h"

#define kLLMouseDigitalBits 16
#define kLLMouseAIChannels  2
#define kLLMouseAOChannels  0
#define kLLMouseAIPeriodMS  5
#define kLLMouseDIPeriodMS  1

@interface LLMouseDataDevice()

@property BOOL buttonDown;
@property (retain, readonly) LLMouseDataSettings *mouseSettings;

@end

@implementation LLMouseDataDevice

- (void)configure;
{
    if (self.mouseSettings == nil) {
        _mouseSettings = [[LLMouseDataSettings alloc] init];
    }
    [self.mouseSettings runPanel];
    [self saveConfiguration];
}

// We have not made provisions for samples arriving at different rates on different channels,
// although that would not be a terrible chore.  We also only send back the x and y eye channels,
// although there is no reason we couldn't load the others (with zeros).

- (NSArray *)deviceAIData;
{
    short c, xValue, yValue;
    unsigned short mouseXBits, mouseYBits;
    float mouseGain;
    double timeNowS, samplePeriodS;
    NSPoint mouseLoc;
    NSMutableData *xData, *yData;
    NSMutableArray *sampleResults;
    
    if (!self.dataEnabled || enabledAIChannels == 0) {
        return nil;
    }
    timeNowS = [LLSystemUtil getTimeS];
    if (timeNowS < nextSampleTimeS) {
        return nil;
    }
    mouseLoc = [NSEvent mouseLocation];
    mouseGain = [[NSUserDefaults standardUserDefaults] floatForKey:kLLMouseGainKey];
    xValue = (mouseLoc.x - origin.x) * mouseGain;
    yValue = (mouseLoc.y - origin.y) * mouseGain;
    xData = [NSMutableData dataWithLength:0];
    yData = [NSMutableData dataWithLength:0];
    samplePeriodS = [self.AIPeriodMS[0] floatValue] / 1000.0;
    while (nextSampleTimeS <= timeNowS) {
        [xData appendBytes:&xValue length:sizeof(short)];
        [yData appendBytes:&yValue length:sizeof(short)];
        nextSampleTimeS += samplePeriodS;
    }
    mouseXBits = [[NSUserDefaults standardUserDefaults] integerForKey:LLMouseXBitsKey];
    mouseYBits = [[NSUserDefaults standardUserDefaults] integerForKey:LLMouseYBitsKey];
    sampleResults = [[NSMutableArray alloc] init];
    for (c = 0; c < kLLMouseADChannels; c++) {
        if (!(enabledAIChannels & (0x01 << c))) {
            sampleResults[c] = [NSMutableData dataWithLength:0];
        }
        else if (mouseXBits & (0x1 << c)) {
            sampleResults[c] = xData;
        }
        else if (mouseYBits & (0x1 << c)) {
            sampleResults[c] = yData;
        }
        else {
            sampleResults[c] = [NSMutableData dataWithLength:0];
        }
    }
    return sampleResults;
}

#define kNumOffTimestamps       2
#define kOffOffset              8

- (NSArray *)deviceDIData;
{
    unsigned short mouseButtonBits, timeTicks;

    if (!self.dataEnabled || enabledDIChannels == 0) {  // no channels enabled
        return nil;
    }
    if ((self.buttonDown && buttonWasDown) || (!self.buttonDown && !buttonWasDown)) { // no change
        return nil;
    }
    // A new button click has just arrived
    long timeMS = ([LLSystemUtil getTimeS] - timestampRefS) * 1000.0;
    mouseButtonBits = [[NSUserDefaults standardUserDefaults] integerForKey:kLLMouseButtonBitsKey];
    NSMutableArray *timestampResults = [NSMutableArray arrayWithCapacity:kLLMouseDigitalBits];
    for (long channel = 0; channel < kLLMouseDigitalBits; channel++) {
         timestampResults[channel] = [NSMutableData dataWithLength:0];
    }
    for (long channel = 0; channel < kLLMouseDigitalBits; channel++) {
        if (mouseButtonBits & (0x01 << channel)) {
            timeTicks = timeMS * (1.0 / [timestampResults[channel] floatValue]);
            long c = channel + ((buttonWasDown && (channel < kNumOffTimestamps)) ? kOffOffset : 0);
            [timestampResults[c] appendBytes:&timeTicks length:sizeof(long)];
        }
    }
    buttonWasDown = !buttonWasDown;
    return timestampResults;
}

- (unsigned long)digitalInputBits;
{
    return (self.buttonDown) ? [[NSUserDefaults standardUserDefaults] integerForKey:kLLMouseButtonBitsKey] :  0;
}

- (void)enableData;
{
    if (!self.dataEnabled) {
        nextSampleTimeS = timestampRefS = [LLSystemUtil getTimeS];
    }
}

- (instancetype)init;
{
    NSString *defaultsPath;
    NSDictionary *defaultsDict;

    if ((self = [super init]) != nil) {
        self.devicePresent = YES;
        self.name = @"Mouse";
        self.services = kAIScan | kDIScan | kConfigure;
        defaultsPath = [[NSBundle bundleForClass:[LLMouseDataDevice class]]
                                                        pathForResource:@"LLMouseDataDevice" ofType:@"plist"];
        defaultsDict = [NSDictionary dictionaryWithContentsOfFile:defaultsPath];
        [[NSUserDefaults standardUserDefaults] registerDefaults:defaultsDict];
        self.AIData = [[NSMutableArray alloc] init];
        self.DIData = [[NSMutableArray alloc] init];
        self.numDeviceAIChannels = kLLMouseAIChannels;
        self.numDeviceAOChannels = kLLMouseAOChannels;
        self.numDeviceDIChannels = kLLMouseDigitalBits;
        [self initDataAndDefaultAIPeriodMS:kLLMouseAIPeriodMS defaultDIMS:kLLMouseDIPeriodMS
                                                                    defaultAOPeriodMS:kLLMouseAOPeriodMS];

    }
    return self;
}

- (void)setMouseState:(long)state;
{
    _buttonDown = (state == kLLLeftMouseDown);
}

- (void)setOrigin:(NSPoint)point;
{
    origin = point;
}

// We can change the sample period, but all sample channels must have the sample sample period

- (BOOL)setAIPeriodMS:(float)newPeriodMS channel:(long)channel;
{
    if (channel >= self.AIPeriodMS.count) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:[NSString stringWithFormat:
                @"Attempt to set sample period %ld of %lu for device %@",
                channel, (unsigned long)self.AIPeriodMS.count, [self name]] terminateAfter:YES];
    }
    [self.AIPeriodMS removeAllObjects];
    for (channel = 0; channel < kLLMouseADChannels; channel++) {
        [self.AIPeriodMS addObject:@(newPeriodMS)];
    }
    return YES;
}

@end
