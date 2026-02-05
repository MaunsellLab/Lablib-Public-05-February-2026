//
// LLVisualStimController.m
// Lablib
//
// Copyright 2018-2026 All rights reserved.
/*

 The LLVisualStimController is at the heart of visual stimulus display in Lablib.  It owns and updates the stimulus
 window, creates and maintains the visual stimuli (which inherit from LLVisualStimulus), and oversees the rendering of
 all visual stimuli.
=======================================================================================================================
 LLTaskPlugins interact with the LLVisualStimController using calls to [task stimController], which is initialized
 by Knot. Plugins should create their visual stimuli when they are activated, and dealloc those stimuli when they
 are deactivated by using the LLVisualStimulusController methods:

 - (LLVisualStimulus *)newVisualStimulusOfType:(LLVisualStimType)theType owner:(id <LLVisualStimOwner>)owner;
 - (void)deleteTaskStimuli;

 Once visual stimuli are created, the plugin can interact with them directly to set their configuration parameters
 (e.g. azimuthDeg, radiusDeg, foreColor) whenever they are disabled.  LLVisualStimuli are created in a disabled state.
 It is possible to display a visual stimulus by calling setEnable:YES followed by setEnable:NO, but the duration of
 display is normally controlled using the onFrame and offFrame properties.  Once a stimulus is enabled, it begins
 counting frames (from 0), and will start displaying when the frame count equals onFrame and stop when the frame count has
 reached offFrame (which is the first frame in which the stimulus is not displayed). Frame counts based on the current
 frame rate can be computed using the LLVisualStimulusController method:

 - (long)durationMStoFrames:(float)durationMS;

 The appearance of a stimulus can be delayed by adding a frame offset to the onFrame and offFrame values.  Once a
 stimulus has been configured (including onFrame and offFrame), it can be displayed using the
 LLVisualStimulusController method:

 - (void)atomicEnable:(NSArray *)theStimuli;

 The argument theStimuli contains an array of one or more stimuli that should appear. They are passed together and
 enabled atomically to ensure that their frame counters are all aligned on the same frame, which will be the first
 frame following the call to atomicEnable.  It is fine to use this method to enable the appearance of additional
 stimuli when the display of other stimuli is currently underway, but their zero frames will be offset by the delay
 and will not correspond to the zero frames of the earlier enabled stimuli. Timing of frames is communicated to the
 plugin using the <LLVisualStimOwner> method:

 - (void)frameRendered:(long)frame actions:(NSArray *)actions fromStimuli:stimuli;

 The plugin object that communicates with the LLVisualStimulusController must follow the <LLVisualStimOwner> protocol
 and must declare itself to the LLVisualStimController when asking for a newVisualStimulusOfType. The owner will receive
 timing notificaitons via its frameRendered method. The first argument (frame) is the frame count. This is a steadily
 incrementing value. Note that this frame count is not the same as the frame counters for LLVisualStimuli, which are
 reset to zero for each stimulus every time it is enabled, and often asynchronous from one stimlus to another.
 The frame argument is useful for timing intervals between events, however.  The remaining two arguments, actions
 and stimuli, are arrays of equal length that hold corresponding entries for a LLVisualStimulus and the action it
 executed. Each LLVisualStimulus will send a report when it turns on and when it turns off.  Frame with no actions to
 report will send two empty arrays.  This is the mechanism by which the plugin learns when stimuli turned on and
 turned off. Note that the call is actually made when the GPU commands have finished executing, which will generally
 be at some relatively fixed interval before the stimuli actually appear on the display.
=======================================================================================================================
 Each LLVisualStimulus is required to execute specific behaviors in order to interact withe LLVisualStimController.

 Each LLVisualStimulus will be initialized by the LLVisualStimulusController using a call to:

 - (instancetype)initWithStimDeviceParams:(LLVisualStimDeviceParams)params;

 In this method, the LLVisualStimulus should prepare all the Metal buffers and pipelines that it will need to render
 stimuli. The LLVisualStimulus must respond to configuration calls from the LLTaskPlugin. When the LLTaskPlugin
 enables a stimulus (using atomicEnable), the LLVisualStimulusController will make repeated calls to the method:

 - (void)prepareNextFrame;

 This method will be called repeatedly to preload buffers that will be needed for rendering the first few frames.  This
 method will also be called after each frame is rendered to keep a queue of buffers ready to be rendered.  When it is
 time to display a stimulus frame, the method:

 - (LLVisualStimResponse)renderUsingEncoder:(id<MTLRenderCommandEncoder>)renderEncoder;

 will be called. This method must execute all the Metal calls to render the image, increment the frameCounter of the
 LLVisualStimulus, and return a response using the LLVisualStimulus makeStimResponse method, which will produce an
 appropriate response for the LLTaskPlugin depending on whether the onFrame or offFrame has been reached. If the
 frameCounter has reached offFrame, renderUsingEncoder must execute:

 self.enabled = NO;

 This call will reset the relevant counters.

 You can stop a visual stimulus prematurely by setting its self.enable to NO, but a more graceful method is to use
 -offAtNextFrame, which will terminate the seqeunce with an off notification the next time the stimulus is rendered.
 
*/

#import <Lablib/LLVisualStimController.h>
#import <Lablib/LLShaderTypes.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLBar.h>
#import <Lablib/LLDiodeStimulus.h>
#import <Lablib/LLDisplayGrid.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLNullStimulus.h>
#import <Lablib/LLPlaid.h>
#import <Lablib/LLRandomDots.h>
#import <Lablib/LLRDKBand.h>
#import <Lablib/LLRDKMixture.h>
#import <Lablib/LLRDKUniform.h>
#import <Lablib/LLText.h>
#import <os/signpost.h>

#define kBytesPerPix            sizeof(vector_uchar4)
#define kFramesToWait           3
#define kPixelsPerDeg           512 / 20;

#define kDefaultDisplayIndex    1           // Index of stim display when more than one display
#define kDiodeRadiusMM          10.0        // offset of the photodiode target from screen corner
#define kMainDisplayIndex       0           // Index of main stimulus display
#define kPixelDepthBits         32          // Depth of pixels in stimulus window
#define kStimWindowFactor       5           // Fractional reduction of stim window relative to display

@interface LLVisualStimController()

@property (nonatomic, strong) os_log_t gLog; // assign, not strong
@property (strong) NSLock *stimListLock;

@end

@implementation LLVisualStimController
{
    NSMutableArray<LLVisualStimulus *> *atomicEnableStim;
    CVDisplayLinkRef displayLink;                   //display link for managing rendering thread
    dispatch_semaphore_t _inFlightSemaphore;        // semaphore for synchronizing with GPU
    id<MTLCommandQueue> _commandQueue;              // commend queue from which we'll get command buffers
    long frameCounter;
    NSLock *renderLock;
    MTLRenderPassStencilAttachmentDescriptor *stencilAttachment;
    NSMutableArray *stimulusList;                   // list of known visual stimuli
    NSLock *textureLock;
}

// This method is useful to restoring a particular stimulus to the list of know stimuli after calling
// removeTaskStimuli.

- (void)addToStimulusList:(LLVisualStimulus *)theVisualStim;
{
    NSUInteger index;
    
    [_stimListLock lock];
    [stimulusList removeObject:theVisualStim];
    for (index = 0; index < stimulusList.count; index++) {
        if (theVisualStim.renderLayer < ((LLVisualStimulus *)stimulusList[index]).renderLayer) {
            break;
        }
    }
    [stimulusList insertObject:theVisualStim atIndex:index];
    [_stimListLock unlock];
}

// We needed to add the following method when we went to 10.7 and changed from capturing the screen device to making
// a window that filled the screen.  When the dispay resolution is changed, the frame of the window needs to be changed.
// This is done, but the OS ends up posting an _adjustWindowToScreen event to the NSWindow, which makes it offset 
// its origin in some strange way.  Switching between tasks that didn't change the mode seemed to fix the offset 
// (through repeated changes to the window frame, but that was unacceptable. The following method intercepts the
// event that is causing the problem.

- (void)adjustWindowToScreen;
{
}

// The order in the enabling list doesn't matter.  Stimuli are rendered in the order of their renderLaying

- (void)atomicEnable:(NSArray *)theStimuli;
{
    [self atomicEnable:theStimuli frameOffset:0L];
}

- (void)atomicEnable:(NSArray<LLVisualStimulus *> *)theStimuli frameOffset:(long)frameOffset;
{
    for (LLVisualStimulus *theStim in theStimuli) {           // get the stimuli to prepare
        if (theStim.enabled) {
            NSLog(@"LLVisualStimController: -atomicEnable: Warning, request to enable enabled stimulus %@ (%p)",
                  theStim.className, theStim);
        }
        [theStim resetCountersWithFrameOffset:frameOffset];   // reset counters to prepare frames
        for (long bufferIndex = 0; bufferIndex < kMaxBuffersInFlight - 1; bufferIndex++) {
            [theStim prepareNextFrame];                       // preload frames for display
        }
    }
    [renderLock lock];
    [atomicEnableStim addObjectsFromArray:theStimuli];                  // add to the enabling array
    [renderLock unlock];
}

// atomicEnable stimuli and set up a photodiode stimulus. The request for the photodiode is ignored if
// the photodiode is inactive. By convention, timing is set up so that the photodiode occurs on the frame before
// the stimulus is it aligned to (so we can compensate for a positive photodiode->stimulus delay). Thus, if the
// photodiode frame is zero (negative frame count), we must shift all onFrames and offFrames by +1
// (+1 - negative frame count). If the photodiode is requested on frame 1 (or later), we can simply set it to
// occur on frame 0 (or later - 1).  This shifting of the onFrame and offFrame is why tasks should always respond
// to kStimOn and kStimOff events, rather than count frames during a stimulus presentation.

-(void)atomicEnable:(NSArray *)theStimuli photodiodeFrame:(long)photodiodeFrame;
{
    if (!self.photodiodeActive) {                           // not using photodiode, just do atomic enable
        [self atomicEnable:theStimuli frameOffset:0L];
        return;
    }
    NSMutableArray *newStimArray = [NSMutableArray arrayWithArray:theStimuli]; // get a mutable array
    if (photodiodeFrame >= 1) {                             // late photodiode, just offset it by -1;
        self.diodeStimulus.onFrame = photodiodeFrame - 1;
        self.diodeStimulus.offFrame = photodiodeFrame;
    }
    else {                                                  // early photodiode, offset everyone
        self.diodeStimulus.onFrame = 0;                     // photodiode comes on first, in sequence
        self.diodeStimulus.offFrame = 1;
        long frameOffset = 1 - photodiodeFrame;             // everyone else is offset from new zero frame
        for (LLVisualStimulus *theStim in newStimArray) {
            [theStim offsetFrames:frameOffset];
        }
    }
    [newStimArray addObject:self.diodeStimulus];
    [self atomicEnable:newStimArray frameOffset:0L];
}

- (NSPoint)centerPointPix;
{
    NSRect r = [self.displays displayBounds:self.displayIndex];
    return NSMakePoint(NSMidX(r), NSMidY(r));
}

- (NSPoint)centerPointPixLLOrigin;
{
    NSRect r = [self.displays displayBoundsLLOrigin:self.displayIndex];
    return NSMakePoint(NSMidX(r), NSMidY(r));
}

- (void)dealloc;
{
    CVDisplayLinkStop(displayLink);
    [textureLock lock];
    [[NSUserDefaults standardUserDefaults] removeObserver:self forKeyPath:kLLViewOriginXDegKey];
    [[NSUserDefaults standardUserDefaults] removeObserver:self forKeyPath:kLLViewOriginYDegKey];
    [textureLock unlock];
}

- (long)delayForElevationDeg:(float)elevationDeg;
{
    float displayHeightDeg = self.displaySizeDeg.height;
    float frameRateHz = self.frameRateHz;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    long adjustedDelayMS = ([defaults boolForKey:@"LLUsePhotodiode"]) ?
        ([defaults integerForKey:@"LLPhotodiodeStartLagMS"]) :
        ([defaults integerForKey:@"LLProgStartLagMS"]);
    elevationDeg = MIN(displayHeightDeg / 2.0, MAX(-displayHeightDeg / 2.0, elevationDeg));
    adjustedDelayMS += (displayHeightDeg / 2.0 - elevationDeg) / displayHeightDeg * 1000.0 / frameRateHz;
    return adjustedDelayMS;
}

// Delete all the task stimuli from the list, sparing the photodiode stimuli. Don't try to remove objects in a loop,
// it will not work well for iterating through the list

- (void)deleteTaskStimuli;
{
    [_stimListLock lock];
    [stimulusList removeAllObjects];
    self.reportPhotodiode = NO;                             // LLTaskPlugins must request this individually
    [stimulusList addObject:self.backDiodeStimulus];        // stimulusList is ordered by renderLayer, so we must
    [stimulusList addObject:self.diodeStimulus];            // load backDiode first
    [_stimListLock unlock];
}

// Setting a enable == NO for a running LLVisualStimulus will effectively disable its display, but is not safe
// because the stimulus might be staged in the array of stimulus ready for an atomic enable.  We need disable
// to make sure the stimulus is not in the enable array before setting enable to NO.

- (void)disable:(NSArray<LLVisualStimulus *> *)theStimuli;
{
    [renderLock lock];
    [atomicEnableStim removeObjectsInArray:theStimuli];
    for (LLVisualStimulus *entry in theStimuli) {
        entry.enabled = NO;
        [entry endDisplay];                                 // handle any clean up
    }
    [renderLock unlock];
}

// Apple: It is highly advisable to contain your rendering loop within an autorelease pool block to avoid possible
// deadlock situations with multiple drawables.

static CVReturn displayLinkCallback(CVDisplayLinkRef displayLink, const CVTimeStamp *now, const CVTimeStamp *outputTime,
                                    CVOptionFlags flagsIn, CVOptionFlags *flagsOut, void *displayLinkContext)
{
    LLVisualStimController *mySelf = (__bridge LLVisualStimController *)displayLinkContext;

    // We start getting CVDisplayLink callbacks long before the OS is ready to start servicing the stim window.
    // Wait until we see the currentDrawable getting refreshed
    @autoreleasepool {
        [mySelf->_view draw];                           // this will call our drawInMTKView method (we're a delegate)
    }
    return 0;
}

- (DisplayParam *)displayParameters;
{
    return &_display;
}

// Return a rectangle with the scale of the display in degrees

- (NSRect)displayRectDeg;
{
    NSSize displayDeg = [self.displays displaySizeDeg:self.displayIndex];    // get current display size
    
    return NSMakeRect(-displayDeg.width / 2.0 - self.scaleOffsetDeg.x, -displayDeg.height / 2.0 - self.scaleOffsetDeg.y,
            displayDeg.width, displayDeg.height);
}

- (NSSize)displaySizeDeg;
{
    return [self.displays displaySizeDeg:self.displayIndex];
}

// The displayLinkCallback method issues a draw command, that causes the MTLView (_view) to get set up, followed
// by a call to drawInMTKView.  Here we simply call render.

- (void)drawInMTKView:(nonnull MTKView *)view
{
    LLVisualStimResponse response;
    id<MTLRenderCommandEncoder> renderEncoder;
    NSMutableArray *respondingStim;                 // visual stimuli giving a response to a frame rendering
    NSMutableArray *stimStates;                     // responses from visual stimuli from a frame rendering
    static os_signpost_id_t signpostID;
    
    @autoreleasepool {
        if (!signpostID) {                                             // create a signpost id for tracking timing
            signpostID = os_signpost_id_generate(self.gLog);
        }
        os_signpost_interval_begin(self.gLog, signpostID, "Frame");         // signpost frame draw start
        
        // Enable all LLVisualStimuli in the enable queue.  Use the renderLock to maintain queue fidelity
        [renderLock lock];
        for (LLVisualStimulus *theStim in atomicEnableStim) {
            theStim.enabled = YES;
        }
        [atomicEnableStim removeAllObjects];
        [renderLock unlock];

        // Create a new command buffer for each render pass to the current drawable.  Add a completion handler to signal
        // _inFlightSemaphore when the GPU has fully finished processing commands for this frame (and buffers can be reused.
        // Each LLVisualStimulus has an owner.  For now, we will assume there is only one owner for all the stimuli,
        // because that is likely to be true forever.  But down the road we could sort out the various responses and
        // send them to different owners.  Having the owners on the LLVisualStimuli serves the purpose of making it
        // impossible for the user to forget to set the owner.
        [textureLock lock];
        id<MTLCommandBuffer> commandBuffer;
    
        // Sometimes when we quit the following line raises an exception. I couldn't track it down, but it only
        // happens at exit.
        @try {
            commandBuffer = [_commandQueue commandBuffer];
        }
        @catch (NSException *exception) {
            NSLog(@"LLVisualStimController drawInMTKView exception: %@ ", exception.name);
            NSLog(@"  Reason: %@ ",exception.reason);
            [textureLock unlock];
            return;
        }
        commandBuffer.label = @"LLCommandBuffer";
        stimStates = [[NSMutableArray alloc] init];
        respondingStim = [[NSMutableArray alloc] init];
        
        // Add the completion handler that will be called after the frame has been fully rendered and displayed
        [commandBuffer addCompletedHandler:^(id<MTLCommandBuffer> buffer) {
            os_signpost_interval_begin(self.gLog, signpostID, "Task");         // signpost frame draw start
            [self->_stimListLock lock];
            for (LLVisualStimulus *theStim in self->stimulusList) {
                if (theStim.enabled) {
                    [theStim renderingCompleted];               // notify LLVisualStimulus the frame is done
                }
            }
            [self->_stimListLock unlock];
            // notify the stimulus owner that the LLVisualStimuli have all been displayed
            [self.stimOwner frameRendered:self->frameCounter states:stimStates fromStimuli:respondingStim];
            [self prepareNextFrame];                            // get LLVisualStimuli to prepare next frame
            if (self.doLogging && respondingStim.count > 0) {
                for (long stimIndex = 0; stimIndex < respondingStim.count; stimIndex++) {
                    long stimState = [stimStates[stimIndex] longValue];
                    NSMutableString *stateString = [NSMutableString stringWithString:
                                        [NSString stringWithFormat:@"   frame %ld ", self->frameCounter]];
                    [stateString appendString:((LLVisualStimulus *)respondingStim[stimIndex]).stimName];
                    if (stimState & kStimOn) {
                        [stateString appendString:@": stimOn"];
                    }
                    if (stimState & kStimComplete) {
                        [stateString appendString:@": stimComplete"];
                    }
                    if (stimState & kStimOff) {
                        [stateString appendString:@": stimOff"];
                    }
                    NSLog(@"%@", stateString);
                }
            }
            self->frameCounter++;
            os_signpost_interval_end(self.gLog, signpostID, "Task");                   // signpost frame draw end
        }];

        // Obtain a renderPassDescriptor generated from the view's drawable textures
        MTLRenderPassDescriptor *renderPassDescriptor = view.currentRenderPassDescriptor;
        if (renderPassDescriptor != nil) {
            // set up the MTLRenderPassDescriptor to create the MTLRenderCommandEncoder
            renderPassDescriptor.stencilAttachment = stencilAttachment;
            renderPassDescriptor.stencilAttachment.loadAction = MTLLoadActionClear;
            renderPassDescriptor.colorAttachments[0].loadAction = MTLLoadActionClear;
            // Create a render command encoder so we can render into something
            renderEncoder = [commandBuffer renderCommandEncoderWithDescriptor:renderPassDescriptor];
            renderEncoder.label = @"LLRenderEncoder";
            [renderEncoder setViewport:(MTLViewport){0.0, 0.0, self.viewportSize.x, self.viewportSize.y, -1.0, 1.0}];
            [renderEncoder setVertexBytes:&_viewportSize length:sizeof(_viewportSize) atIndex:LLVertexInputIndexViewportSize];
            [self->_stimListLock lock];
            for (long index = 0; index < stimulusList.count; index++) {
                if ([(LLVisualStimulus *)stimulusList[index] enabled]) {
                    response = [stimulusList[index] renderUsingEncoder:renderEncoder];
                    if (response.stimulus != nil &&
                                        ((response.stimulus != self.diodeStimulus) || self.reportPhotodiode)) {
                        [respondingStim addObject:response.stimulus];
                        [stimStates addObject:[NSNumber numberWithLong:response.state]];
                    }
                }
            }
            [self->_stimListLock unlock];
            [renderEncoder endEncoding];
            [commandBuffer presentDrawable:view.currentDrawable];   // schedule presentation once framebuffer is complete
        }
        [commandBuffer commit];         // finalize rendering here & push the command buffer to the GPU

        // We still get some tearing if the stim display size is changed while drawing. Doesn't help to unlock after the
        // command has been completed. Probably related to changing the texture for previously rendered frames.
        // The solution might be to re-render a set of frames after the resizing (but this would happen many times
        // during the course of one re-sizing effort
        [self->textureLock unlock];
        os_signpost_interval_end(self.gLog, signpostID, "Frame");                   // signpost frame draw end
    }
}

- (void)encodeWithCoder:(nonnull NSCoder *)aCoder
{
}

// Display or remove the photodiode stimulus.  Waits for screen display before returning
- (void)flashPhotodiode;
{
    self.diodeStimulus.onFrame = 0;                     // set photodiode to come on
    self.diodeStimulus.offFrame = 1;                    // for only one frame
    [self atomicEnable:[NSArray arrayWithObject:self.diodeStimulus]];
}

- (float)frameRateHz;
{
    return [self.displays frameRateHz:self.displayIndex];
}

// We own a LLVisualStimulus, so we have to conform to the LLVisualStimOwner protocol
- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
}

- (instancetype)init;
{
    if ((self =  [super initWithWindowNibName:@"LLStimController"]) == nil) {
        return nil;
    }
    // Logging setup
    _gLog = os_log_create("org.lablib.knot", OS_LOG_CATEGORY_POINTS_OF_INTEREST);
    _displays = [[LLDisplays alloc] init];                      // get stimulus displays
    _displayIndex = _displays.numDisplays - 1;                  // use main if only one display, otherwise use the last
    if (_displayIndex < 0) {
        return nil;
    }
    _display = [_displays displayParameters:_displayIndex];     // get the stimulus display parameters
    [_displays setDisplayMode:_displayIndex size:CGSizeMake(_display.widthPix, _display.heightPix)
                     bitDepth:_display.pixelBits frameRate:_display.frameRateHz];
    NSRect displayBoundsPix = [_displays displayBoundsLLOrigin:_displayIndex];
    renderLock = [[NSLock alloc] init];
    atomicEnableStim = [[NSMutableArray alloc] init];

    [self.window makeKeyAndOrderFront:self];                    // force window to be allocated
    _view = self.window.contentView;
    _view.paused = YES;                                         // set up to use explicit calls to [_view draw]
    _view.enableSetNeedsDisplay = NO;
    _view.preferredFramesPerSecond = _display.frameRateHz;

    // Decide whether to go fullscreen
    NSSize stimWindowSizeDeg, stimWindowSizePix;
    if (_displayIndex == 0) {                                   // main display -- not fullscreen
        NSRect stimBoundsPix;
        stimBoundsPix.size = NSMakeSize(displayBoundsPix.size.width / kStimWindowFactor,
                                        displayBoundsPix.size.height / kStimWindowFactor);
        stimBoundsPix.origin.x = displayBoundsPix.size.width - stimBoundsPix.size.width - 25;
        stimBoundsPix.origin.y = displayBoundsPix.size.height - stimBoundsPix.size.height -
                                                        [[NSApp mainMenu] menuBarHeight] - 25;
        [self.window setFrame:stimBoundsPix display:NO];
        stimWindowSizePix = [self.window contentRectForFrameRect:(NSRect)self.window.frame].size;
    }
    else {
        _fullscreen = YES;                                  // flag fullscreen mode
        self.window.styleMask = NSWindowStyleMaskBorderless;
        self.window.level = NSMainMenuWindowLevel + 1;      // move window to front of all windows
        [self.window setFrame:displayBoundsPix display:NO];
        [self.window setCollectionBehavior:NSWindowCollectionBehaviorFullScreenPrimary];
        stimWindowSizePix = [_displays displayBounds:_displayIndex].size;
    }
    self.window.delegate = self;                            // to handle window opening and closing
    float degPerPix = [_displays displaySizeDeg:_displayIndex].width / _display.widthPix;
    stimWindowSizeDeg.height = stimWindowSizePix.height * degPerPix;
    stimWindowSizeDeg.width = stimWindowSizePix.width * degPerPix;
    [self setScaleOffsetDeg:NSMakePoint(0.0, 0.0)];
    [_displays dumpCurrentDisplayMode:(int)_displayIndex];
    textureLock = [[NSLock alloc] init];
    _stimListLock = [[NSLock alloc] init];
    stimulusList = [[NSMutableArray alloc] init];
    _device = MTLCreateSystemDefaultDevice();       // need to get correct GPU for 2 screens, we expect just 1 GPU
    _view.device = _device;
    if (!_view.device) {
        NSLog(@"LLStimController: Metal is not supported on this device");
        return self;
    }
    _view.clearColor = MTLClearColorMake(0.5, 0.5, 0.5, 1.0);
    _view.clearStencil = 0x00;
    _commandQueue = [_view.device newCommandQueue];      // Create the command queue

    // Create the stencil attachment and use mtkView to create a texture for the attachment
    stencilAttachment = [[MTLRenderPassStencilAttachmentDescriptor alloc] init];
    [self mtkView:_view drawableSizeWillChange:_view.drawableSize]; // initialize with view size
    _view.delegate = self;

    // Initialize a photodiode targets.
    VisualStimDesc stimDesc = {.name = @"DiodeFront", .type = kDiodeStimulus, .owner = (id<LLVisualStimOwner>)self,
                    .renderLayer = 11};
    _diodeStimulus = (LLDiodeStimulus *)[self newVisualStimulus:stimDesc];
    [_diodeStimulus setForeColor:[NSColor colorWithDeviceRed:1.0 green:1.0 blue:1.0 alpha:1.0]];
    _reportPhotodiode = NO;                                     // most LLTasks don't want these reports
    stimDesc.name = @"DiodeBack";
    stimDesc.renderLayer = 10;
    _backDiodeStimulus = (LLDiodeStimulus *)[self newVisualStimulus:stimDesc];
    [_backDiodeStimulus setForeColor:[NSColor colorWithDeviceRed:0.0 green:0.0 blue:0.0 alpha:1.0]];

    [self setPhotodiodeScreenPosition];
    [self setPhotodiodeState:[[NSUserDefaults standardUserDefaults] boolForKey:@"LLUsePhotodiode"]];
    _monitor = [[LLIntervalMonitor alloc] initWithID:@"Stimulus" description:@"Stimulus frame intervals"];
    [_monitor setTargetIntervalMS:1000.0 / _display.frameRateHz];
    frameCounter = 0;

    CVDisplayLinkCreateWithCGDisplay([_displays displayID:_displayIndex], &displayLink);
    CVDisplayLinkSetOutputCallback(displayLink, &displayLinkCallback, (__bridge void * _Nullable)(self));
    CVDisplayLinkStart(displayLink);                                // activate the display link

    CVTimeStamp outTime;
    CVDisplayLinkGetCurrentTime(displayLink, &outTime);

    [[NSUserDefaults standardUserDefaults] addObserver:self forKeyPath:kLLViewOriginXDegKey
                                               options:NSKeyValueObservingOptionNew context:NULL];
    [[NSUserDefaults standardUserDefaults] addObserver:self forKeyPath:kLLViewOriginYDegKey
                                               options:NSKeyValueObservingOptionNew context:NULL];
    [self showWindow:self];
    return self;
}

// Called whenever view changes orientation or is resized. Save the size of the drawable as we'll pass these
// values to our vertex shader when we draw

- (void)mtkView:(nonnull MTKView *)view drawableSizeWillChange:(CGSize)size
{
    MTLTextureDescriptor *textureDescriptor = [[MTLTextureDescriptor alloc] init];
    textureDescriptor.textureType = MTLTextureType2D;               // default value
    textureDescriptor.pixelFormat = MTLPixelFormatStencil8;
    textureDescriptor.width = size.width;
    textureDescriptor.height = size.height;
    textureDescriptor.depth = 1;                                    // default value
    textureDescriptor.mipmapLevelCount = 1;                         // default value
    textureDescriptor.resourceOptions = MTLResourceStorageModePrivate;
    textureDescriptor.usage = MTLTextureUsageRenderTarget;
    [textureLock lock];
    stencilAttachment.texture = [_device newTextureWithDescriptor:textureDescriptor];
    _viewportSize.x = size.width;
    _viewportSize.y = size.height;
    [textureLock unlock];
    if (self.diodeStimulus != nil && self.backDiodeStimulus != nil) {
        [self setPhotodiodeScreenPosition];
    }
}

// Return a new LLVisualStimulus.  The stimulus is intialized and added to the list of know stimuli.  Stimuli
// are rendered in the order that they are created (whenever they are individually enabled), not in the order
// in which they were enabled.

- (LLVisualStimulus *)newVisualStimulus:(VisualStimDesc)stimDesc;
{
    LLVisualStimDeviceParams params;
    LLVisualStimulus *theVisualStim;

//    params.device = _device;
    params.stimView = self.view;
    params.pixelFormat = _view.colorPixelFormat;
    params.frameRateHz = [_displays frameRateHz:self.displayIndex];
    params.pixelsPerDeg = [self.displays pixelsPerDeg:self.displayIndex];
    switch (stimDesc.type) {
        case kFixTarget:
            theVisualStim = [[LLFixTarget alloc] initWithStimDeviceParams:params];
            break;
        case kBar:
            theVisualStim = [[LLBar alloc] initWithStimDeviceParams:params];
            break;
        case kDiodeStimulus:
            theVisualStim = [[LLDiodeStimulus alloc] initWithStimDeviceParams:params];
            break;
        case kGabor:
            theVisualStim = [[LLGabor alloc] initWithStimDeviceParams:params];
            break;
        case kPlaid:
            theVisualStim = [[LLPlaid alloc] initWithStimDeviceParams:params];
            break;
        case kRandomDots:
            theVisualStim = [[LLRandomDots alloc] initWithStimDeviceParams:params];
            break;
        case kRDKBand:
            theVisualStim = [[LLRDKBand alloc] initWithStimDeviceParams:params];
            break;
        case kRDKMixture:
            theVisualStim = [[LLRDKMixture alloc] initWithStimDeviceParams:params];
            break;
        case kRDKUniform:
            theVisualStim = [[LLRDKUniform alloc] initWithStimDeviceParams:params];
            break;
        case kDisplayGrid:
            theVisualStim = [[LLDisplayGrid alloc] initWithStimDeviceParams:params];
            break;
        case kNullStimulus:
            theVisualStim = [[LLNullStimulus alloc] initWithStimDeviceParams:params];
            break;
        case kText:
            theVisualStim = [[LLText alloc] initWithStimDeviceParams:params];
            break;
    }
    [theVisualStim setDisplays:self.displays displayIndex:self.displayIndex];
    theVisualStim.viewOffsetPix = self.scaleOffsetPix;
    if (stimDesc.name != nil) {
        theVisualStim.stimName = stimDesc.name;
    }
    theVisualStim.owner = stimDesc.owner;
    // For now, we will assign all the stimuli to the owner of the most recent stimulus allocated
    self.stimOwner = stimDesc.owner;
    theVisualStim.renderLayer = stimDesc.renderLayer;
    [self addToStimulusList:theVisualStim];
    return theVisualStim;
 }

- (void)observeValueForKeyPath:(NSString *)key ofObject:(id)object change:(NSDictionary *)change context:(void *)c;
{
    if ([key isEqualTo:kLLViewOriginXDegKey] || [key isEqualTo:kLLViewOriginYDegKey]) {
        [self setScaleOffsetDeg:self.scaleOffsetDeg];
    }
}

- (void)prepareNextFrame;
{
    [_stimListLock lock];
    for (LLVisualStimulus *theStim in stimulusList) {
        if (theStim.enabled) {
            [theStim prepareNextFrame];
        }
    }
    [_stimListLock unlock];
}

- (void)scaleDisplay;
{
}

- (BOOL)setDisplayMode:(DisplayModeParam)newMode;
{
    // First check whether we already have an acceptable display set up
    newMode.frameRateHz = (newMode.frameRateHz == 0) ? self.display.frameRateHz : newMode.frameRateHz;
    newMode.pixelBits = (newMode.pixelBits == 0) ? self.display.pixelBits : newMode.pixelBits;
    newMode.widthPix = (newMode.widthPix == 0) ? self.display.widthPix : newMode.widthPix;
    newMode.heightPix = (newMode.heightPix == 0) ? self.display.heightPix : newMode.heightPix;
    if (newMode.frameRateHz == self.display.frameRateHz && newMode.pixelBits == self.display.pixelBits &&
                    newMode.widthPix == self.display.widthPix && newMode.heightPix == self.display.heightPix) {
        return YES;                                             // already using this mode, do nothing
    }
    if (self.displayIndex != 0) {                                    // fullscreen display?
        [self.displays setDisplayMode:self.displayIndex size:CGSizeMake(newMode.widthPix, newMode.heightPix)
                   bitDepth:newMode.pixelBits frameRate:newMode.frameRateHz];
        [self.displays dumpCurrentDisplayMode:(int)self.displayIndex];
        _display = [self.displays displayParameters:self.displayIndex];        // get new display parameters
        [self.monitor setTargetIntervalMS:1000.0 / self.display.frameRateHz];    // assign monitor new framerate
    }
    _view.preferredFramesPerSecond = _display.frameRateHz;
    return YES;
}

- (void)setPhotodiodeState:(BOOL)state;
{
    if (state && !self.photodiodeActive) {
        self.photodiodeActive = YES;
        self.backDiodeStimulus.offFrame = -1;
        self.backDiodeStimulus.onFrame = 0;
        [self atomicEnable:[NSArray arrayWithObject:self.backDiodeStimulus]];
    }
    else if (!state && self.photodiodeActive) {
        self.photodiodeActive = self.backDiodeStimulus.enabled = self.diodeStimulus.enabled = NO;
    }
}

- (void)setPhotodiodeScreenPosition;
{
    NSSize stimWindowSizePix, stimWindowSizeDeg;
    
    float diodeRadiusDeg = kDiodeRadiusMM / _display.widthMM * [_displays displaySizeDeg:_displayIndex].width;
    _diodeStimulus.radiusDeg = _backDiodeStimulus.radiusDeg = diodeRadiusDeg;
    if (_displayIndex == 0) {                                           // main display -- not fullscreen
        stimWindowSizePix = [self.window contentRectForFrameRect:(NSRect)self.window.frame].size;
    }
    else {
        stimWindowSizePix = [_displays displayBounds:_displayIndex].size;
    }
    float degPerPix = [_displays displaySizeDeg:_displayIndex].width / _display.widthPix;
    stimWindowSizeDeg.width = stimWindowSizePix.width * degPerPix;
    stimWindowSizeDeg.height = stimWindowSizePix.height * degPerPix;
    float azimuthFactor = ([[NSUserDefaults standardUserDefaults] boolForKey:@"LLPhotodiodeOnLeft"]) ? -1.0 : 1.0;
    [_diodeStimulus setAzimuthDeg:azimuthFactor * stimWindowSizeDeg.width / 2 - self.scaleOffsetDeg.x
                - azimuthFactor * _diodeStimulus.radiusDeg
                elevationDeg:-stimWindowSizeDeg.height / 2 - self.scaleOffsetDeg.y + _diodeStimulus.radiusDeg];
    [_backDiodeStimulus setAzimuthDeg:azimuthFactor * stimWindowSizeDeg.width / 2 - self.scaleOffsetDeg.x
                - azimuthFactor * _backDiodeStimulus.radiusDeg
                elevationDeg:-stimWindowSizeDeg.height / 2 - self.scaleOffsetDeg.y + _backDiodeStimulus.radiusDeg];
}

// Respond to a request to change the offset of the scale origin.  The requested offset is added to the
// viewport physical offset, which is set in the Dispaly Parameters dialog of Knot.
- (void)setScaleOffsetDeg:(NSPoint)offsetDeg;
{
    NSPoint viewOriginDeg;

    viewOriginDeg.x = [[NSUserDefaults standardUserDefaults] floatForKey:kLLViewOriginXDegKey];
    viewOriginDeg.y = [[NSUserDefaults standardUserDefaults] floatForKey:kLLViewOriginYDegKey];
    _scaleOffsetDeg = offsetDeg;
    float pixPerDeg = self.display.widthPix / [self.displays displaySizeDeg:self.displayIndex].width;
    _scaleOffsetPix.x = (offsetDeg.x + viewOriginDeg.x) * pixPerDeg;
    _scaleOffsetPix.y = (offsetDeg.y + viewOriginDeg.y) * pixPerDeg;
    dispatch_async(dispatch_get_main_queue(), ^{
        [self setPhotodiodeScreenPosition];
    });
    
    // Pass the offsets to the visual stimuli.  Note that we are passing the offset degrees, not the
    // viewOriginDeg.  I don't believe that viewOriginDeg is used anymore.  We are just passing the offsetDeg
    // in degrees and pixels. 
    NSNotification *theNotification = [NSNotification notificationWithName:kViewOriginChangedNotification
                                    object:self
                                    userInfo:[NSDictionary dictionaryWithObjectsAndKeys:
                                              [NSNumber numberWithFloat:_scaleOffsetPix.x], kLLViewOriginXPixKey,
                                              [NSNumber numberWithFloat:_scaleOffsetPix.y], kLLViewOriginYPixKey,
                                              [NSNumber numberWithFloat:offsetDeg.x], kLLViewOriginXDegKey,
                                              [NSNumber numberWithFloat:offsetDeg.y], kLLViewOriginYDegKey,
                                              nil]];
    [[NSNotificationCenter defaultCenter] postNotification:theNotification];
}

- (void)showDisplayParametersPanel;
{
    [self.displays showDisplayParametersPanel:self.displayIndex];
}

- (void)signpostEventWithName:(NSString *)name message:(NSString * _Nullable)message
{
    const char *cmsg = message.length ? message.UTF8String : "";
    os_signpost_event_emit(self.gLog, OS_SIGNPOST_ID_EXCLUSIVE,
                           "Experiment Event", "%{public}s %{public}s", name.UTF8String, cmsg);
}

- (NSSize)windowSize {
    return self.window.frame.size;
}

// 220419: When the stimulus window is on a Thunderbolt display (as a second display), it sometimes gets moved after
// it is created, as if it is picking up save autosaveFrame.  It is usually centered in the middle of the main
// display. I've tried to track this down without any luck. For now I am just detecting when this happens and putting
// the window back where I want it.

- (void)windowDidMove:(NSNotification *)notification;
{
    if (!self.fullscreen) {
        return;
    }
    [self.window setFrame:[_displays displayBoundsLLOrigin:_displayIndex] display:NO];
}

// Needed for photodiode testing by Knot

- (void)windowDidChangeOcclusionState:(NSNotification *)notification
{
    if (self.window.occlusionState & NSWindowOcclusionStateVisible) {
        [[NSNotificationCenter defaultCenter] postNotificationName:@"windowDidChangeOcclusionState"
                        object:self userInfo:nil];
    }
}

- (BOOL)windowShouldClose:(NSNotification *)aNotification;
{
    [self.window orderOut:self];
    [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    return NO;                                                 // don't close; we just order out so we can restore
}

@end
