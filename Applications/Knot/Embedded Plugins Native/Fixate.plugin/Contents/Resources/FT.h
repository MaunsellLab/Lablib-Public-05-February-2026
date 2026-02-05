/*
 *  FT.h
 *  Fixate
 *
 *  Created by John Maunsell on Thu Sep 11 2003.
 *  Copyright 2003-2023. All rights reserved.
 *
 */

#define kRewardBit          0x0001
#define kAIPeriodMS     5
#define kSamplePeriodS      (kAIPeriodMS / 1000.0)
#define kSpikeChannels      2                        // One channels spikes, one channel stim pulses
#define kTimestampTickMS    1

#define kFTFixateJitterPCKey        @"FTFixateJitterPC"
#define kFTFixateMSKey              @"FTFixateMS"
#define kFTFixWindowWidthDegKey     @"FTFixWindowWidthDeg"
#define kFTMaxPreStimMSKey          @"FTMaxPreStimMS"
#define kFTMinPreStimMSKey          @"FTMinPreStimMS"
#define kFTTaskModeKey              @"FTTaskMode"

