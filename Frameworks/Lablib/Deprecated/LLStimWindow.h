//
//  LLStimWindow.h
//  Lablib
//
//  Created by John Maunsell on Sun May 04 2003.
//  Copyright (c) 2004. All rights reserved.
//

#import "LLDisplays.h"
#import "LLIntervalMonitor.h"
#import "LLFixTarget.h"

@interface LLStimWindow : NSWindow<NSWindowDelegate> { 

@protected
    NSRect              contentBounds;
    double              contrast;
    DisplayParam        display;
    long                displayIndex;
    long                durationMS;
    NSLock              *openGLLock;
    NSOpenGLContext     *stimOpenGLContext;
    BOOL                stimulating;
}

@property (NS_NONATOMIC_IOSONLY, readonly) NSPoint centerPointPix;
@property (NS_NONATOMIC_IOSONLY, readonly) NSPoint centerPointPixLLOrigin;
@property (NS_NONATOMIC_IOSONLY, readonly, strong) LLFixTarget *diodeStimulus;
@property (NS_NONATOMIC_IOSONLY, readonly) long displayIndex;
@property (NS_NONATOMIC_IOSONLY, readonly) DisplayParam *displayParameters;
@property (NS_NONATOMIC_IOSONLY, readonly) NSRect displayRectDeg;
@property (NS_NONATOMIC_IOSONLY, readonly) NSSize displaySizeDeg;
@property (NS_NONATOMIC_IOSONLY, readonly, strong) LLDisplays *displays;
@property (NS_NONATOMIC_IOSONLY, readonly) float frameRateHz;
@property (NS_NONATOMIC_IOSONLY, readonly) BOOL fullscreen;
@property (NS_NONATOMIC_IOSONLY, readonly, strong) LLIntervalMonitor *monitor;
@property (NS_NONATOMIC_IOSONLY, readonly) BOOL mouseInside;
@property (NS_NONATOMIC_IOSONLY, readonly) NSPoint mouseLocationDeg;
@property (NS_NONATOMIC_IOSONLY) NSPoint scaleOffsetDeg;

- (NSPoint)degPointFromPixPoint:(NSPoint)pointPix;
- (NSSize)degSizeFromPixSize:(NSSize)sizePix;
- (void)erase;
- (void)flushBuffer;
- (void)grayScreen;
- (instancetype)initWithDisplayIndex:(long)displayIndex contentRect:(NSRect)cRect;
- (void)lock;
- (NSPoint)pixPointFromDegPoint:(NSPoint)pointDeg;
- (NSSize)pixSizeFromDegSize:(NSSize)sizeDeg;
- (void)scaleDisplay;
- (BOOL)setDisplayMode:(DisplayModeParam)mode;
//- (void)setPhotodiodeState:(BOOL)newState;
- (void)showDisplayParametersPanel;
- (void)unlock;

@end
