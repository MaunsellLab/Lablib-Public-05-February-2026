//
//  LLSynthDataSettings.h
//  Lablib
//
//  Created by John Maunsell on Monday, September 26, 2005.
//  Copyright 2005-2023. All rights reserved.
//

@import AppKit;

@interface LLSynthDataSettings : NSWindowController {

	IBOutlet NSMatrix		*spikeButtonBits;
}

- (IBAction)changeSpikes:(id)sender;
- (IBAction)ok:(id)sender;

- (void)loadValues;
- (void)runPanel;

@end
