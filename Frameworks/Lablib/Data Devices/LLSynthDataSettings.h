//
// LLSynthDataSettings.h
// Lablib
//
// Copyright 2005-2026. All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLSynthDataSettings : NSWindowController {

	IBOutlet NSMatrix		*spikeButtonBits;
}

- (IBAction)changeSpikes:(id)sender;
- (IBAction)ok:(id)sender;

- (void)loadValues;
- (void)runPanel;

@end
