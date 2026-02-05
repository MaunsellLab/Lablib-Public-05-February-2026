//
// LLPhotodiodeTest.m
// Lablib
//
// Copyright 2021-2026 All rights reserved.
//

#import <Lablib/LLPhotodiodeTest.h>
#import <Lablib/LLVisualStimParams.h>

#define kLLNumDiodeTriggersKey  @"LLNumDiodeTriggers"
#define kLLDiodeIntervalFramesKey  @"LLDiodeIntervalFrames"

@interface LLPhotodiodeTest()

@property (retain, readonly) LLDataDeviceController *dataController;
@property (retain, readonly) LLSockets *socket;
@property (retain, readonly) LLVisualStimController *stimController;
@property (retain) NSTimer *testTimer;
@property BOOL testRunning;

@end

@implementation  LLPhotodiodeTest {

}

- (void)awakeFromNib;
{
    self.framerateTextField.stringValue = [NSString stringWithFormat:@"Frame Rate %.3f Hz, %.3f ms Interval",
                               self.stimController.frameRateHz, 1000.0 / self.stimController.frameRateHz];
    [self.window makeFirstResponder:_runStopButton];
}

- (IBAction)close:(id)sender;
{
    [NSApp stopModal];
    [[self window] orderOut:self];
}

- (void)doTests;
{
    [NSApp runModalForWindow:[self window]];
}

- (instancetype)initWithSocket:(LLSockets *)socket dataController:(LLDataDeviceController *)data visualStimController:(LLVisualStimController *)stim;
{
    if ((self = [super initWithWindowNibName:@"LLPhotodiodeTest"]) != nil) {
        [[NSUserDefaults standardUserDefaults] registerDefaults:
            [NSDictionary dictionaryWithObjects:[NSArray arrayWithObjects:@5, @60, nil]
            forKeys:[NSArray arrayWithObjects:kLLNumDiodeTriggersKey, kLLDiodeIntervalFramesKey, nil]]];
        _dataController = data;
        _socket = socket;
        _stimController = stim;
    }
    return self;
}

- (BOOL)oneShotTest;
{
    LLDataDevice *diodeDevice = [self.dataController deviceForDataOfType:@"photodiode"];
    BOOL result = [diodeDevice testPhotodiode];
//    self.stimController.diodeStimulus.onFrame = self.stimController.diodeStimulus.offFrame = -1;
//    self.stimController.backDiodeStimulus.onFrame = self.stimController.backDiodeStimulus.offFrame = -1;
//    self.stimController.diodeStimulus.enabled = self.stimController.backDiodeStimulus.enabled = NO;
    return result;
}

- (IBAction)runStopTest:(id)sender;
{
    if (self.testRunning) {
        [self testEnd:self.testTimer];
    }
    else {
        LLDataDevice *diodeDevice = [self.dataController deviceForDataOfType:@"photodiode"];
        [diodeDevice enableData];
        self.testRunning = YES;
        self.runStopButton.title = @"Stop Test";
        long numDiodeTriggers = [[NSUserDefaults standardUserDefaults] integerForKey:kLLNumDiodeTriggersKey];
        long triggerInterval = [[NSUserDefaults standardUserDefaults] integerForKey:kLLDiodeIntervalFramesKey];
        NSMutableArray *stimSequence = [[NSMutableArray alloc] init];
        for (long t = 0; t < numDiodeTriggers; t++) {
            LLVisualStimParams *stimParams =  [[LLVisualStimParams alloc] init];
            stimParams.onFrame = t * triggerInterval;
            stimParams.offFrame = stimParams.onFrame + 1;
            [stimSequence addObject:stimParams];
        }
        [self.stimController.diodeStimulus setStimSequence:stimSequence];
        [self.stimController atomicEnable:[NSArray arrayWithObject:self.stimController.diodeStimulus]];
        // We need to put a timer on the modal window run loop.
        NSMethodSignature *signature = [[self class] instanceMethodSignatureForSelector:@selector(testEnd:)];
        NSInvocation *invoke = [NSInvocation invocationWithMethodSignature:signature];
        [invoke setTarget:self];
        [invoke setSelector:@selector(testEnd:)];
        self.testTimer = [NSTimer timerWithTimeInterval:
                        (double)triggerInterval * numDiodeTriggers / self.stimController.frameRateHz + 0.1
                        invocation:(NSInvocation *)invoke repeats:NO];
        [[NSRunLoop currentRunLoop] addTimer:self.testTimer forMode:NSModalPanelRunLoopMode];
    }
}

- (void)testEnd:(NSTimer*)theTimer;
{
    self.testRunning = NO;
    [self.testTimer invalidate];
    self.testTimer = nil;
    self.runStopButton.title = @"Run Test";
    self.stimController.diodeStimulus.enabled = NO;
    LLDataDevice *diodeDevice = [self.dataController deviceForDataOfType:@"photodiode"];
    [diodeDevice disableData];
    // LLDataDeviceController would not normally read from unenabled devices, so we must force a read.
    [self.dataController readDataFromDevices];
    NSData *timestamps = [self.dataController dataOfType:@"photodiode"];
    if (timestamps.length > 0) {
        short *pTimes = (short *)timestamps.bytes;
        unsigned short numTimes = timestamps.length / sizeof(short);
        NSLog(@"LLPhotodiodeTest:testEnd:  %.4ld: %8d", 0L, pTimes[0]);
        for (long i = 1; i < numTimes; i++) {
            NSLog(@"LLPhotodiodeTest:testEnd:  %.4ld: %8d (%d)", i, pTimes[i], pTimes[i] - pTimes[i - 1]);
        }
    }
}

@end
