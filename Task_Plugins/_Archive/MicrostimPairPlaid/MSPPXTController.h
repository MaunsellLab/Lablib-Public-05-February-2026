//
//  MSPPXTController.h
//  Experiment
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2003. All rights reserved.
//

extern NSString	*trialWindowVisibleKey;
extern NSString	*trialWindowZoomKey;

@interface MSPPXTController : NSWindowController {

	float			baseContentViewWidthPix;				// original width of view frame (and bounds)
    NSSize			staticWindowFrame;

    IBOutlet		NSScrollView *scrollView;
    IBOutlet		LLXTView *xtView;
    IBOutlet		NSPopUpButton *zoomButton;
}

- (IBAction)changeFreeze:(id)sender;
- (IBAction)changeZoom:(id)sender;
- (void)positionZoomButton;
- (void)processSampleData:(NSData *)data channel:(long)channel;
- (void)setScaleFactor:(float)factor;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
