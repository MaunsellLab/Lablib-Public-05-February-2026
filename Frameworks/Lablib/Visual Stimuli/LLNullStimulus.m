//
// LLNullStimulus.m
// Lablib
//
// Copyright 2019-2026. All rights reserved.
//
// The null stimulus does no rendering.  It is useful for counting off display frames and creating responses for
// the host app.  This is useful, for instance, when a laser needs to be triggered with a specific offset from
// some visual stimulus.

#import <Lablib/LLNullStimulus.h>

@implementation LLNullStimulus
{
}

- (instancetype)initWithStimDeviceParams:(LLVisualStimDeviceParams)params;
{
    if ((self = [super init]) == nil) {
        return nil;
    }
    self.stimName = @"NullStim";                                // make our keys different from other LLVisualStimuli
    frameRateHz = params.frameRateHz;
    return self;
}

- (void)prepareNextFrame;
{
    [renderLock lock];
    long stimFrameCount;
    long frameToPrepare = [self nextFrameToPrepare:&stimFrameCount];
    if ((frameToPrepare < 0) || kNoBuffersAvailable) {
        [renderLock unlock];
        return;
    }
    lastFramePrepared = frameToPrepare;
    numBuffersPrepared++;
    [renderLock unlock];
}

- (LLVisualStimResponse)renderUsingEncoder:(id<MTLRenderCommandEncoder>)renderEncoder;
{
    LLVisualStimResponse response = [self makeFrameResponse];
    if (nextFrameToRender < 0) {                            // all done rendering
        return response;
    }
    if (response.state & kStimSequenceDone) {               // if we've reached the off frame, disable and return
        self.enabled = NO;                                  // don't increment frameCounter after disabling
        lastFramePrepared = nextFrameToRender = -1;
        response.state &= ~kStimSequenceDone;               // strip out the sequence done flag
        return response;
    }
    [renderLock lock];                                      // must not render during a disable
    if (nextFrameToRender == self.frameCounter) {
        numBuffersRendered++;
        numBuffersSent++;
        if (self.verbose > 2) {
            NSLog(@"%@ %@ (%p) renderUsingEncoder: rendered frame %ld (total %ld)", bindingName, self.stimName, 
                  self, self.frameCounter, numBuffersRendered);
            if (self.verbose > 3) {
                NSLog(@"%@", [self description]);
            }
        }
        nextFrameToRender = [self nextFrameToRender:nextFrameToRender];
    }
    self.frameCounter++;
    [renderLock unlock];                                    // have to unlock to permit the disable
    return response;
}

@end
