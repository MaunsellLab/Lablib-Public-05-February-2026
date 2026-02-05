/*
ARFStimuli.m
Stimulus generation
December 26, 2004 John Maunsell
*/

#import "ARF.h"
#import "ARFStimuli.h"
#import "ARFDigitalOut.h"
#import <unistd.h>
#import "ARFUtilities.h"

#define		k100msSound			    @"200Hz100msSq"
#define		k200msSound			    @"200Hz200msSq"
#define		k300msSound			    @"200Hz300msSq"

@implementation ARFStimuli

- (void) dealloc;
{
    [fixSpot release];
    [super dealloc];
}

- (void)drawFixSpot;
{
    [task.stimWindow lock];
    task.stimWindow.scaleOffsetDeg = task.eyeCalibrator.offsetDeg;
    [task.stimWindow scaleDisplay];
    glClear(GL_COLOR_BUFFER_BIT);
    [fixSpot draw];
    [[NSOpenGLContext currentContext] flushBuffer];
    [task.stimWindow unlock];
}

- (void)erase;
{
    [task.stimWindow lock];
    glClearColor(0.5, 0.5, 0.5, 0);
    glClear(GL_COLOR_BUFFER_BIT);
    [[NSOpenGLContext currentContext] flushBuffer];
    [task.stimWindow unlock];
}

// Auditory stimulus
- (void)startStimSequence:(BOOL)state;
{
    float toneSoundVol = 0.0;
    NSSound *toneSound = nil;
    long toneDelayUS = 1000*[[NSUserDefaults standardUserDefaults] integerForKey:ARFToneDelayMSKey];
    
    if (stimulusOn) {
        return;
    }
    stimulusOn = YES;
    NSLog(@"Stimulus On = %hhd",[stimuli stimulusOn]);
   
    // Laser stim
    [stimTrainDevice stimulate];
    if (trial.stimTrial) {
        [stimTrainDevice outputDigitalEvent:kPulseTrainOnDigitOutCode withData:(kPulseTrainOnDigitOutCode+1)];
        NSLog(@"Event = Laser On");
        [[task dataDoc] putEvent:@"laserOn"];
    }
    
    if (!trial.toneTrial && trial.stimTrial) {
        [[task dataDoc] putEvent:@"laserAloneOn"];
        [stimTrainDevice outputDigitalEvent:kLaserAloneOnDigitOutCode withData:(kLaserAloneOnDigitOutCode+1)];
        NSLog(@"Event = LaserAlone On");
    }
    

    // tone volume
    if (trial.toneTrial) {
       long toneIntensity = [[NSUserDefaults standardUserDefaults] integerForKey:ARFToneIntensityKey];
       toneSoundVol= log10f(1 + 0.09*toneIntensity);
    }
    else if (!trial.toneTrial) {
        toneSoundVol =0;
    }
   
    // tone duration
    long toneMS = [[NSUserDefaults standardUserDefaults] integerForKey:ARFToneDurationMSKey];
    NSLog(@"Tone index %ld", toneMS);
    
    if (toneMS==0) {
            toneSound = [NSSound soundNamed:k100msSound];
            NSLog(@"Tone: 100 ms");
    }
    else if (toneMS==1) {
            toneSound = [NSSound soundNamed:k200msSound];
            NSLog(@"Tone: 200 ms");
    }
    else if (toneMS==2) {
        toneSound = [NSSound soundNamed:k300msSound];
        NSLog(@"Tone: 300 ms");
    }

    [toneSound setVolume: toneSoundVol];
    
    if ([toneSound isPlaying]) {   // won't play again if it's still playing
        [toneSound stop];
    }
 
    usleep((int)toneDelayUS + kMinGatePorchMS*1000);   // time delay for toneOn w.r.t. shutter on, 25ms
    [toneSound play];			    // play sound
    
    stimulusOn = NO;
    
    NSLog(@"Event = ToneOn");
    [[task dataDoc] putEvent:@"toneOn"];
     if (trial.toneTrial && !trial.stimTrial) {
         [[task dataDoc] putEvent:@"toneAloneOn"];
         [stimTrainDevice outputDigitalEvent:kToneAloneOnDigitOutCode withData:(kToneAloneOnDigitOutCode+1)];
         NSLog(@"Event = ToneAlone On");
     }
     else if (trial.toneTrial && trial.stimTrial) {
         [[task dataDoc] putEvent:@"toneLaserOn"];
         [stimTrainDevice outputDigitalEvent:kToneLaserOnDigitOutCode withData:(kToneLaserOnDigitOutCode+1)];
             NSLog(@"Event = Tone+Laser On");
             NSLog(@"Tone delay from LaserOn =  %ld", toneDelayUS/1000);
     }
    trial.toneDelayMS = [[NSUserDefaults standardUserDefaults] integerForKey:ARFToneDelayMSKey];
    
    
    //[digitalOut outputEvent:kStimulusOnDigitOutCode withData:(kStimulusOnDigitOutCode+1)];
    [stimTrainDevice outputDigitalEvent:kStimulusOnDigitOutCode withData:(kStimulusOnDigitOutCode+1)];
   
    
}

- (BOOL)stimulusOn;
{
    
    return stimulusOn;
}

- (LLFixTarget *)fixSpot;
{
    return fixSpot;
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        fixSpot = [[LLFixTarget alloc] init];
        [fixSpot setState:YES];
        [[NSUserDefaults standardUserDefaults] registerDefaults:
                    @{ARFFixForeColorKey: [NSArchiver archivedDataWithRootObject:[NSColor whiteColor]]}];
        [[NSUserDefaults standardUserDefaults] registerDefaults:
                    @{ARFFixBackColorKey: [NSArchiver archivedDataWithRootObject:[NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:1.0]]}];

// For each of the entries in the settings dialog, set the fix spot
// to the current value and set up to receive report when the value changes.
 
        [fixSpot bindValuesToKeysWithPrefix:@"ARF"];
        [fixSpot setBackOnRed:0.5 green:0.5 blue:0.5];
    }
    return self;
}
@end
