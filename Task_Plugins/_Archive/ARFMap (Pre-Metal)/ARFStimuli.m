/*
ARFStimuli.m
Stimulus generation
December 26, 2004 John Maunsell
*/

#import "ARF.h"
#import "ARFStimuli.h"
#import "ARFDigitalOut.h"
#import <unistd.h>

#define		k100msSound			    @"200Hz100msSq"
#define		k200msSound			    @"200Hz200msSq"
#define		k300msSound			    @"200Hz300msSq"

@implementation ARFStimuli

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        VisualStimDesc stimDesc = {.type = kFixTarget, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 1};
        _fixSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
        
        [_fixSpot setBackOnRed:0.5 green:0.5 blue:0.5];
#if MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_14
        NSError *error;
        [[NSUserDefaults standardUserDefaults] registerDefaults:
         @{ARFFixForeColorKey:[NSKeyedArchiver archivedDataWithRootObject:
                            [NSColor colorWithCalibratedRed:1 green:1 blue:1 alpha:1.0]
                            requiringSecureCoding:YES error:&error]}];
        [[NSUserDefaults standardUserDefaults] registerDefaults:
         @{ARFFixBackColorKey:[NSKeyedArchiver archivedDataWithRootObject:
                            [NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:1.0]
                            requiringSecureCoding:YES error:&error]}];
#else
        [[NSUserDefaults standardUserDefaults] registerDefaults:
                    @{ARFFixForeColorKey:[NSKeyedArchiver archivedDataWithRootObject:
                    [NSColor colorWithCalibratedRed:1 green:1 blue:1 alpha:1.0]]}];
        [[NSUserDefaults standardUserDefaults] registerDefaults:
                    @{ARFFixBackColorKey:[NSKeyedArchiver archivedDataWithRootObject:
                    [NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:1.0]]}];
#endif
        [_fixSpot bindValuesToKeysWithPrefix:@"ARF"];
    }
    return self;
}

- (void)releaseStimuli;
{
    [self.fixSpot unbindValues];
    self.fixSpot = nil;
}

- (void)setFixSpotState:(BOOL)state;
{
    if (state && !self.fixSpotOn) {
        self.fixSpotOn = YES;
        self.fixSpot.onFrame = 0;
        self.fixSpot.offFrame = 100;
        [task.stimController atomicEnable:[NSArray arrayWithObject:self.fixSpot]];
    }
    else if (!state && self.fixSpotOn) {
        self.fixSpotOn = NO;
        [self.fixSpot offAtNextFrame];
    }
}

// Auditory stimulus
- (void)startStimSequence:(BOOL)state;
{
    float toneSoundVol;
    NSSound *toneSound = nil;
        
    if (self.stimulusOn) {
        return;
    }
    self.stimulusOn = YES;

    // tone volume
    long toneIntensity = [[NSUserDefaults standardUserDefaults] integerForKey:ARFToneIntensityKey];
    toneSoundVol= log10f(1 + 0.09 * toneIntensity);
    
    // tone duration
    long toneMS = [[NSUserDefaults standardUserDefaults] integerForKey:ARFToneDurationMSKey];
    NSLog(@"Tone index %ld", toneMS);
    
    if (toneMS == 0) {
            toneSound = [NSSound soundNamed:k100msSound];
            NSLog(@"Tone: 100 ms");
    }
    else if (toneMS == 1) {
            toneSound = [NSSound soundNamed:k200msSound];
            NSLog(@"Tone: 200 ms");
    }
    else if (toneMS == 2) {
        toneSound = [NSSound soundNamed:k300msSound];
        NSLog(@"Tone: 300 ms");
    }
    
    [toneSound setVolume: toneSoundVol];
    
    if ([toneSound isPlaying]) {   // won't play again if it's still playing
        [toneSound stop];
    }
    
    NSLog(@"Event = ToneOn");
    [[task dataDoc] putEvent:@"toneOn"];
    [digitalOut outputEvent:kStimulusOnDigitOutCode withData:(kStimulusOnDigitOutCode+1)];
    [toneSound play];			    // play juice sound
    self.stimulusOn = NO;
}

// Stop on-going stimulation and clear the display

- (void)stopAllStimuli;
{
    [self setFixSpotState:NO];
}

- (NSRect)windowFrame;
{
    return task.stimController.window.frame;
}

@end
