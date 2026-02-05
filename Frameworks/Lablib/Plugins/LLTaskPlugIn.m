//
// LLTaskPlugIn.m
// Lablib
//
// Copyright 2004-2026. All rights reserved.
//

#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLSounds.h>
#import <Lablib/LLSystemUtil.h>
#import "LLMatlabEngine.h"

@interface LLTaskPlugIn()
{
    TaskMode taskMode;
}

@property NSDictionary *monkeySoundDict;
@property NSDictionary *mouseSoundDict;

@end

@implementation LLTaskPlugIn

- (void)activate;
{
    [self.settingsController configureForPlugin:self.bundle prefix:self.prefix];
    [self.dataController configureForPlugin:self.prefix];
    self.active = YES;
}

- (void)deactivate:(id)sender;
{
    [self.settingsController saveSettings];
    self.active = NO;
}

- (void)dealloc;
{
    free(self.currentEyesDeg);
}

- (IBAction)doReset:(id)sender;
{
}

- (IBAction)doReward:(id)sender;
{
    [self.behaveMonitor doRewardForEOT:kEOTNoCode];
}

- (IBAction)doRFMap:(id)sender;
{
    if (self.host == nil) {
        return;
    }
    SEL selector = NSSelectorFromString(@"doRFMap");
    IMP imp = [self.host methodForSelector:selector];
    void (*func)(id, SEL) = (void *)imp;
    func(self.host, selector);
}

- (IBAction)doRunStop:(id)sender;
{
    static double lastStopTimeS = -1;

    switch (self.mode) {
        case kTaskIdle:
            // Don't start running if we just got the second click of a double click
            if ([LLSystemUtil getTimeS] - lastStopTimeS > 0.75) {
                self.mode = kTaskRunning;
            }
            break;
        case kTaskRunning:
            self.mode = kTaskStopping;
            lastStopTimeS = [LLSystemUtil getTimeS];
          break;
        case kTaskStopping:
        default:
            self.mode = kTaskIdle;
            lastStopTimeS = [LLSystemUtil getTimeS];
            break;
    }
}

// This method can be overwritten if your plugin needs some custom processing.  But you should call
// [super handleEvent:theEvent] to run this code if you want the keyboard data device to work.
- (BOOL)handleEvent:(NSEvent *)theEvent;
{
    BOOL eventHandled = NO;

    if (theEvent.type == NSEventTypeKeyDown) {
        return [self.behaveMonitor handleKeyDown:theEvent.keyCode];
    }
    return eventHandled;
}

- (BOOL)handlesEvents;
{
    return (self.behaveMonitor.monitoredBehavior == kKeyboard);
}

- (instancetype)init;
{
    return [self initWithPrefix:@"???"];
}

- (instancetype)initWithPrefix:(NSString *)taskPrefix;
{
    if ((self = [super init])) {
        _bundle = [NSBundle bundleForClass:[self class]];
        _name = [[_bundle.bundlePath lastPathComponent] stringByDeletingPathExtension];
        _prefix = taskPrefix;
        _monkeySoundDict = [LLSounds monkeySoundDict];
        _mouseSoundDict = [LLSounds mouseSoundDict];
        _writingDataFile = NO;
        _observerKeys = [[LLObserverKeys alloc] init];
        _currentEyesDeg = malloc(2 * sizeof(NSPoint));
        _usesGit = NO;
   }
    return self;
}

- (void)initializationDidFinish;
{
}

- (TaskMode)mode;
{
    taskMode = self.taskStatus.mode;
    return taskMode;
}

- (void)playSoundNamed:(NSString *)soundKey;
{
    NSString *soundFileName;

    if (!self.behaveMonitor.playSounds) {
        return;
    }
    NSString *configKey = [LLTextUtil capitalize:@"animalConfig" prefix:self.prefix];
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:configKey]) {
        case kMonkeyConfig:
            soundFileName = self.monkeySoundDict[soundKey.lowercaseString];
            break;
        case kMouseConfig:
            soundFileName = self.mouseSoundDict[soundKey.lowercaseString];
            break;
        default:
            soundFileName = nil;
            break;
    }
    if (soundFileName != nil) {
        [self stopSoundFileNamed:soundFileName];      // won't play again if it's current playing
        NSSound *theSound = [NSSound soundNamed:soundFileName];
        [theSound play];
    }
    else {
        NSLog(@"LLTaskPlugin:playSoundName: Unrecognized sound with key %@", soundKey);
    }
}

- (void)postSpikeData:(NSData *)data channel:(long)channel;
{
    TimestampData spikeTimestamp;
    
    if (data != nil) {
        spikeTimestamp.channel = channel;
        long numSpikes = data.length / sizeof(short);
        short *spikePtr = (short *)data.bytes;
        for (long spikeIndex = 0; spikeIndex < numSpikes; spikeIndex++) {
            spikeTimestamp.time = *spikePtr++;
            [self.dataDoc putEvent:@"spike" withData:(Ptr)&spikeTimestamp];
        }
    }
}

- (void)registerDefaults;
{
    NSString *pluginValuesPath;
    NSDictionary *pluginValuesDict;

    if ((pluginValuesPath = [self.bundle pathForResource:@"UserDefaults" ofType:@"plist"]) == nil) {
        return;
    }
    if ((pluginValuesDict = [NSDictionary dictionaryWithContentsOfFile:pluginValuesPath]) == nil) {
        return;
    }
    [[NSUserDefaults standardUserDefaults] registerDefaults:pluginValuesDict];
}

// Set all task defaults back to their originally registered values. When they are removed from the
// user settings domain, searches will continue to the registration domain, where the default values
// are stored. Subsequently entered user values will supercede the registration domain values. 
- (void)resetDefaults;
{
    NSString *pluginValuesPath;
    NSDictionary *pluginValuesDict;
    
    if ((pluginValuesPath = [self.bundle pathForResource:@"UserDefaults" ofType:@"plist"]) == nil) {
        return;
    }
    if ((pluginValuesDict = [NSDictionary dictionaryWithContentsOfFile:pluginValuesPath]) != nil) {
        NSArray *allKeys = pluginValuesDict.allKeys;
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        for (NSString *theKey in allKeys) {
            [defaults removeObjectForKey:theKey];
        }
    }
}

- (DisplayModeParam)requestedDisplayMode;
{
    displayMode.widthPix = 0;                                // 0 signifies don't care: video is left unchanged
    displayMode.heightPix = 0;
    displayMode.pixelBits = 0;
    displayMode.frameRateHz = 0;
    return displayMode;
}

- (void)setMode:(TaskMode)newMode;
{
    self.controlPanel.taskMode = self.taskStatus.mode = taskMode = newMode;
    NSString *key = [self.prefix stringByAppendingString:@"TaskStatus"];
    [[NSUserDefaults standardUserDefaults] setInteger:self.mode forKey:key];
    [self.dataDoc putEvent:@"taskMode" withData:&taskMode];
    switch (taskMode) {
        case kTaskRunning:
            runStopMenuItem.title = @"Stop";
            runStopMenuItem.keyEquivalent = @".";
            break;
        case kTaskStopping:
            runStopMenuItem.title = @"Stop Now";
            runStopMenuItem.keyEquivalent = @".";
            break;
        case kTaskIdle:
            runStopMenuItem.title = @"Run";
            runStopMenuItem.keyEquivalent = @"r";
            break;
        default:
            break;
    }
}

- (void)stopSoundFileNamed:(NSString *)soundFileName;
{
    NSSound *sound = [NSSound soundNamed:soundFileName];

    if (sound.playing) {
        [sound stop];
    }
}

// We block the Run command until matlab has finished launching

- (BOOL)validateMenuItem:(NSMenuItem *)menuItem;
{
    return (menuItem.action != @selector(doRunStop:)) || !self.matlabEngine.launching;
}

@end
