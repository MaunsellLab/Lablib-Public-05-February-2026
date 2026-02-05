//
// LLVisualStimController.h
// Lablib
//
// Copyright 2018-2026 All rights reserved.
//

#import <MetalKit/MetalKit.h>
#import <Lablib/LLDisplays.h>
#import <Lablib/LLIntervalMonitor.h>
#import <Lablib/LLVisualStimulus.h>
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLDiodeStimulus.h>

@interface LLVisualStimController : NSWindowController <MTKViewDelegate, NSWindowDelegate, LLVisualStimOwner> {

}
NS_ASSUME_NONNULL_BEGIN
@property (readonly, strong) LLDiodeStimulus *backDiodeStimulus;
@property (readonly) NSPoint centerPointPix;
@property (readonly) NSPoint centerPointPixLLOrigin;
@property (readonly, strong) LLDiodeStimulus *diodeStimulus;
@property (readonly) id<MTLDevice> device;                          // The device (aka GPU) we're using to render
@property (readonly) DisplayParam display;
@property (readonly) long displayIndex;
@property (readonly) DisplayParam *displayParameters;
@property (readonly) NSRect displayRectDeg;
@property (readonly) NSSize displaySizeDeg;
@property (readonly, strong) LLDisplays *displays;
@property BOOL doLogging;
@property (readonly) float frameRateHz;
@property (readonly) BOOL fullscreen;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property (readonly) BOOL mouseInside;
@property (readonly) NSPoint mouseLocationDeg;
@property BOOL photodiodeActive;
@property BOOL photodiodeLeft;
@property BOOL reportPhotodiode;                                    // report photodiode stimulus to LLTasks
@property (nonatomic) NSPoint scaleOffsetPix;
@property (nonatomic) NSPoint scaleOffsetDeg;
@property (strong) id<LLVisualStimOwner>stimOwner;
@property (strong) MTKView *view;                                   // the MTKView
@property vector_uint2 viewportSize;                               // current size of our view
- (void)addToStimulusList:(LLVisualStimulus *)theVisualStim;
- (void)atomicEnable:(NSArray *)theStimuli;
- (void)atomicEnable:(NSArray *)theStimuli frameOffset:(long)frameOffset;
- (void)atomicEnable:(NSArray *)theStimuli photodiodeFrame:(long)photodiodeFrame;
- (long)delayForElevationDeg:(float)elevationDeg;
- (void)deleteTaskStimuli;
- (void)disable:(NSArray *)theStimuli;
- (void)flashPhotodiode;
- (NSPoint)mouseLocationDeg;
- (LLVisualStimulus *)newVisualStimulus:(VisualStimDesc)stimDesc;
- (void)scaleDisplay;
- (BOOL)setDisplayMode:(DisplayModeParam)mode;
- (void)setPhotodiodeScreenPosition;
- (void)setPhotodiodeState:(BOOL)state;
- (void)setScaleOffsetDeg:(NSPoint)scaleOffsetDeg;
- (void)showDisplayParametersPanel;
- (void)signpostEventWithName:(nonnull NSString *)name message:(nullable NSString *)message;
NS_ASSUME_NONNULL_END

@end
