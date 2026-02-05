//
// LLSynthDataSettings.m
// Lablib
//
// Copyright 2005-2026. All rights reserved.
//

#import <Lablib/LLSynthDataSettings.h>
#import <Lablib/LLSynthDataDevice.h>

@implementation LLSynthDataSettings

- (IBAction)changeSpikes:(id)sender;
{
    unsigned short bitPattern;
    
    NSArray *selectedCells = spikeButtonBits.selectedCells;
    for (long index = bitPattern = 0; index < selectedCells.count; index++) {
        bitPattern |= (0x1 << [selectedCells[index] tag]);
    }
    [[NSUserDefaults standardUserDefaults] setInteger:bitPattern forKey:kLLSynthSpikesKey];
    for (long index = 0; index < kLLSynthDigitalBits; index++) {
        if (!(bitPattern & (0x1 << index))) {
            [spikeButtonBits cellAtRow:index column:0].state = NSControlStateValueOff;
        }
    }
}

- (instancetype)init;
{
    if ((self =  [super initWithWindowNibName:@"LLSynthDataSettings"])) {
        self.windowFrameAutosaveName = @"LLSynthDataSettings";
        [self window];                    // Force window to load
    }   
    return self;
}

- (void)loadValues;
{
    unsigned short bits = [[NSUserDefaults standardUserDefaults] integerForKey:kLLSynthSpikesKey];
    for (long index = 0; index < kLLSynthDigitalBits; index++) {
        [spikeButtonBits cellAtRow:index column:0].state = ((bits & (0x1 << index)) > 0)
                            ? NSControlStateValueOn : NSControlStateValueOff;
    }
}

- (IBAction)ok:(id)sender;
{
    [NSApp stopModal];
}

- (void)runPanel;
{
    [self loadValues];
    [NSApp runModalForWindow:self.window];
    [self.window orderOut:self];
}

@end
