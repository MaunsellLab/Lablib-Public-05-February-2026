//
//  LLStimWindow.m
//  Lablib
//
//  Created by John Maunsell on Sun December 26, 2004.
//  Copyright (c) 2003-2006. All rights reserved.
//

#import "LLStimWindow.h"
#import "LLSystemUtil.h"
#import <OpenGL/gl.h>

#define kDefaultDisplayIndex    1           // Index of stim display when more than one display
#define kDiodeOffsetMM          10          // offset of the photodiode target from screen corner
#define kMainDisplayIndex       0           // Index of main stimulus display
#define kPixelDepthBits         32          // Depth of pixels in stimulus window
#define kStimWindowFactor       5           // How much to reduce the size of stim window relative to display

#define kLLMidGray              0.5
#define kPI                     (atan(1) * 4)
#define kDegPerRadian           (180.0 / kPI)

#define kAdjusted(color, contrast)  (kLLMidGray + (color - kLLMidGray) / 100.0 * contrast)

@implementation LLStimWindow

// We needed to add the following method when we went to 10.7 and changed from capturing the screen device to making
// a window that filled the screen.  When the dispay resolution is changed, the frame of the window needs to be changed.
// This is done, but the OS ends up posting an _adjustWindowToScreen event to the NSWindow, which makes it offset 
// its origin in some strange way.  Switching between tasks that didn't change the mode seemed to fix the offset 
// (through repeated changes to the window frame, but that was unacceptale. The following method intercepts the 
// event that is causing the problem.

- (void)_adjustWindowToScreen;
{
}

- (NSPoint)centerPointPix;
{
    NSRect r;
    
    r = [self.displays displayBounds:displayIndex];
    return NSMakePoint(NSMidX(r), NSMidY(r));
}

- (NSPoint)centerPointPixLLOrigin;
{
    NSRect r;
    
    r = [self.displays displayBoundsLLOrigin:displayIndex];
    return NSMakePoint(NSMidX(r), NSMidY(r));
}

- (NSPoint)degPointFromPixPoint:(NSPoint)pointPix;
{
    NSPoint pointDeg;
    NSSize displayDeg;
    long heightPix, widthPix;

    heightPix = self.contentView.bounds.size.height;
    widthPix = self.contentView.bounds.size.width;
    displayDeg = [self.displays displaySizeDeg:displayIndex];
    pointDeg.x = -displayDeg.width / 2.0 - self.scaleOffsetDeg.x + pointPix.x / widthPix * displayDeg.width;
    pointDeg.y = -displayDeg.height / 2.0 - self.scaleOffsetDeg.y + pointPix.y / heightPix * displayDeg.height;
    return pointDeg;
}

- (NSSize)degSizeFromPixSize:(NSSize)sizePix;
{
    NSSize sizeDeg;
    NSSize displayDeg;
    long heightPix, widthPix;
    heightPix = self.contentView.bounds.size.height;
    widthPix = self.contentView.bounds.size.width;
    displayDeg = [self.displays displaySizeDeg:displayIndex];
    sizeDeg.width = sizePix.width / widthPix * displayDeg.width;
    sizeDeg.height = sizePix.height / heightPix * displayDeg.height;
    return sizeDeg;
}

- (long)displayIndex;
{
    return displayIndex;
}

- (DisplayParam *)displayParameters;
{
    return &display;
}

// Return a rectangle with the scale of the display in degrees

- (NSRect)displayRectDeg;
{
    NSSize displayDeg = [self.displays displaySizeDeg:displayIndex];    // get current display size
    
    return NSMakeRect(-displayDeg.width / 2.0 - self.scaleOffsetDeg.x, -displayDeg.height / 2.0 - self.scaleOffsetDeg.y,
            displayDeg.width, displayDeg.height);
}

- (NSSize)displaySizeDeg;
{
    return [self.displays displaySizeDeg:displayIndex];
}

- (void)erase;
{
    [self lock];
    glClear(GL_COLOR_BUFFER_BIT | GL_STENCIL_BUFFER_BIT);
    [[NSOpenGLContext currentContext] flushBuffer];
    [self unlock];
}

- (void)flushBuffer;
{
    [[NSOpenGLContext currentContext] flushBuffer];
}

- (float)frameRateHz;
{
    return [self.displays frameRateHz:displayIndex];
}

- (void)grayScreen;
{
    [self lock];
    glClearColor(kLLMidGray, kLLMidGray, kLLMidGray, 0);
    glClear(GL_COLOR_BUFFER_BIT | GL_STENCIL_BUFFER_BIT);
    [[NSOpenGLContext currentContext] flushBuffer];
    glFinish();
    [self unlock];
}

- (instancetype)initWithDisplayIndex:(long)dIndex contentRect:(NSRect)cRect;
{
    NSRect dRectPix;
    NSSize stimWindowSizeDeg, stimWindowSizePix;
    float diodeOffsetDeg;
//    mmPerDeg, degPerPix;
    const GLint swapParam = 1;
    NSOpenGLPixelFormatAttribute windowedAttrib[] = {
        NSOpenGLPFANoRecovery, NSOpenGLPFAAccelerated, NSOpenGLPFADoubleBuffer,
        NSOpenGLPFAColorSize, (NSOpenGLPixelFormatAttribute) 24,
        NSOpenGLPFAAlphaSize, (NSOpenGLPixelFormatAttribute) 8,
        NSOpenGLPFADepthSize, (NSOpenGLPixelFormatAttribute) 0,
        NSOpenGLPFAStencilSize, (NSOpenGLPixelFormatAttribute) 8,
        NSOpenGLPFAAccumSize, (NSOpenGLPixelFormatAttribute) 0,
        0                       // must be null terminated
                                //        NSOpenGLPFAWindow, (NSOpenGLPixelFormatAttribute) 0
    };
    NSOpenGLPixelFormat *fmt;

    if (dIndex < 0) {
        return nil;
    }
    switch (dIndex) {
        case 0:                                        // only one display, create stimulus window on it
            self = [super initWithContentRect:cRect styleMask:NSWindowStyleMaskTitled |
                    NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable
                    backing:NSBackingStoreBuffered defer:NO];
            break;
        case 1:                                                 // more than one screen, we're using the second one
        default:                                                //   regardless of the number of screens
        self = [super initWithContentRect:cRect styleMask:NSWindowStyleMaskBorderless
                    backing:NSBackingStoreBuffered defer:NO];
            _fullscreen = YES;                                   // flag fullscreen mode
            self.level = NSMainMenuWindowLevel + 1;          // move window to front of all windows
            break;
    }
    displayIndex = dIndex;                          // with self initialized, we can now use instance variables
    openGLLock = [[NSLock alloc] init];
    _displays = [[LLDisplays alloc] init];
    display = [_displays displayParameters:displayIndex];    // get the stimulus display parameters
    if (_fullscreen) {
        if ([_displays setDisplayMode:displayIndex size:CGSizeMake(display.widthPix, display.heightPix)
                            bitDepth:display.pixelBits frameRate:display.frameRateHz]) {
            [_displays dumpCurrentDisplayMode:(int)displayIndex];
        }
    }
    else {
        dRectPix = [_displays displayBoundsLLOrigin:displayIndex];
        stimWindowSizePix = NSMakeSize(dRectPix.size.width / kStimWindowFactor, dRectPix.size.height / kStimWindowFactor);
        self.contentAspectRatio = stimWindowSizePix;
        [self setTitle:NSLocalizedString(@"Stimulus", @"Stimulus Window Title")];
    }
    self.delegate = self;                // set up to receive delegate messages (for resize)
    fmt = [[NSOpenGLPixelFormat alloc] initWithAttributes:windowedAttrib];
    if (fmt == nil) {
        NSLog(@"Cannot create NSOpenGLPixelFormat");
        return nil;
    }
    self.contentView = [[NSOpenGLView alloc] initWithFrame:NSMakeRect(0, 0, display.widthPix, display.heightPix)
                                                  pixelFormat:fmt];
    stimOpenGLContext = [self.contentView openGLContext];
    [stimOpenGLContext makeCurrentContext];
    [stimOpenGLContext setValues:&swapParam forParameter:NSOpenGLCPSwapInterval];
    [self makeKeyAndOrderFront:nil];
    [self grayScreen];
    contentBounds = self.contentView.bounds;

    // Initialize a photodiode target.  If we're not fullscreen, we're mapping the fullscreen size onto the window,
    // so the display size in degrees is correct in either case.

    _diodeStimulus = [[LLFixTarget alloc] init];
    [_diodeStimulus setShape:kLLCircle];
    [_diodeStimulus setRadiusDeg:1.0];
    [_diodeStimulus setState:1];
    stimWindowSizeDeg = [_displays displaySizeDeg:displayIndex];
//    degPerPix = [_displays displaySizeDeg:displayIndex].width / display.widthPix;
    diodeOffsetDeg =  kDiodeOffsetMM / display.widthMM * [_displays displaySizeDeg:displayIndex].width;
    [_diodeStimulus setAzimuthDeg:-stimWindowSizeDeg.width / 2 + diodeOffsetDeg
                     elevationDeg:-stimWindowSizeDeg.height / 2 + diodeOffsetDeg];
    _monitor = [[LLIntervalMonitor alloc] initWithID:@"Stimulus" description:@"Stimulus frame intervals"];
    [_monitor setTargetIntervalMS:1000.0 / display.frameRateHz];
    return self;
}

- (void)lock;
{
    [openGLLock lock];
    [stimOpenGLContext makeCurrentContext];
    if (self.contentView) {
        [self.contentView lockFocus];
    }
}

// Returns whether the mouse is current in the window

- (BOOL)mouseInside;
{
    return NSPointInRect(self.mouseLocationOutsideOfEventStream, contentBounds);
}

// Return the current moust location, scaled to degree

- (NSPoint)mouseLocationDeg;
{
    NSPoint mousePix, mouseDeg;
    NSSize displayDeg;
    long heightPix, widthPix;

    mousePix = self.mouseLocationOutsideOfEventStream;
    displayDeg = [self.displays displaySizeDeg:displayIndex];
    heightPix = self.contentView.bounds.size.height;
    widthPix = self.contentView.bounds.size.width;
    mouseDeg.x = -displayDeg.width / 2.0 - self.scaleOffsetDeg.x + mousePix.x / widthPix * displayDeg.width;
    mouseDeg.y = -displayDeg.height / 2.0 - self.scaleOffsetDeg.y + mousePix.y / heightPix * displayDeg.height;
    return mouseDeg;
}

- (NSPoint)pixPointFromDegPoint:(NSPoint)pointDeg;
{
    NSPoint pointPix;
    NSSize displayDeg;
    long heightPix, widthPix;

    heightPix = self.contentView.bounds.size.height;
    widthPix = self.contentView.bounds.size.width;
    displayDeg = [self.displays displaySizeDeg:displayIndex];
    pointPix.x = widthPix / 2 + widthPix * (pointDeg.x + self.scaleOffsetDeg.x) / displayDeg.width;
    pointPix.y = heightPix / 2 + heightPix * (pointDeg.y + self.scaleOffsetDeg.y) / displayDeg.height;
    return pointPix;
}

- (NSSize)pixSizeFromDegSize:(NSSize)sizeDeg;
{
    NSSize sizePix;
    NSSize displayDeg;
    long heightPix, widthPix;
    heightPix = self.contentView.bounds.size.height;
    widthPix = self.contentView.bounds.size.width;
    displayDeg = [self.displays displaySizeDeg:displayIndex];
    sizePix.width = sizeDeg.width / displayDeg.width * widthPix;
    sizePix.height = sizeDeg.height / displayDeg.height * heightPix;
    return sizePix;
}

- (BOOL)setDisplayMode:(DisplayModeParam)newMode;
{
    
// First check whether we already have an acceptable display set up

    newMode.frameRateHz = (newMode.frameRateHz == 0) ? display.frameRateHz : newMode.frameRateHz;
    newMode.pixelBits = (newMode.pixelBits == 0) ? display.pixelBits : newMode.pixelBits;
    newMode.widthPix = (newMode.widthPix == 0) ? display.widthPix : newMode.widthPix;
    newMode.heightPix = (newMode.heightPix == 0) ? display.heightPix : newMode.heightPix;
    if (newMode.frameRateHz == display.frameRateHz &&  newMode.pixelBits == display.pixelBits &&
                    newMode.widthPix == display.widthPix && newMode.heightPix == display.heightPix) {
        return YES;                                             // already using this mode, do nothing
    }
    if (displayIndex != 0) {                                    // fullscreen display?
        [openGLLock lock];
        [self.displays setDisplayMode:displayIndex size:CGSizeMake(newMode.widthPix, newMode.heightPix)
                   bitDepth:newMode.pixelBits frameRate:newMode.frameRateHz];
        [self.displays dumpCurrentDisplayMode:(int)displayIndex];
        display = [self.displays displayParameters:displayIndex];        // get new display parameters
        [self.monitor setTargetIntervalMS:1000.0 / display.frameRateHz];    // assign monitor new framerate
        [self setFrame:[self.displays displayBoundsLLOrigin:displayIndex] display:NO];
        [stimOpenGLContext makeCurrentContext];
        glViewport(0, 0, (int)display.widthPix, (int)display.heightPix);
        [openGLLock unlock];
    }
    [self grayScreen];
    return YES;
}

- (void)scaleDisplay;
{
    NSSize displayDeg = [self.displays displaySizeDeg:displayIndex];    // get current display size;

// Set up the calibration, including the offset
// We do not need to lock, because this is called from within functions that lock.

    glMatrixMode(GL_PROJECTION);
    glLoadIdentity();
    glOrtho(-displayDeg.width / 2.0 - self.scaleOffsetDeg.x, displayDeg.width / 2.0 - self.scaleOffsetDeg.x,
            -displayDeg.height / 2.0 - self.scaleOffsetDeg.y, displayDeg.height / 2.0 - self.scaleOffsetDeg.y, -1.0, 1.0);
}

- (void)showDisplayParametersPanel {

    [self.displays showDisplayParametersPanel:displayIndex];
}

- (void)unlock;
{
    glFlush();                                                        // flush any pending commands
    if (self.contentView) {
        [self.contentView unlockFocus];
    }
    [openGLLock unlock];
}

-(NSSize)windowWillResize:(NSWindow *)sender toSize:(NSSize)frameSize;
{
    display.widthPix = frameSize.width;
    display.heightPix = frameSize.height;
    [stimOpenGLContext makeCurrentContext];
    glViewport(0, 0, (GLint)display.widthPix, (GLint)display.heightPix);
    dispatch_async(dispatch_get_main_queue(), ^{
        self->contentBounds = self.contentView.bounds;
    });
    return frameSize;
}

@end
