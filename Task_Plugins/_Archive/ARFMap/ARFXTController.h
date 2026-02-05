//
// ARFXTController.h
// Knot
//
// Copyright 2003-2025. All rights reserved.
//

extern NSString	*trialWindowVisibleKey;
extern NSString	*trialWindowZoomKey;

@interface ARFXTController : NSWindowController {
}

- (IBAction) changeFreeze:(id)sender;
- (IBAction) changeZoom:(id)sender;
- (void) positionZoomButton;
- (void) setScaleFactor:(double)factor;
- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
