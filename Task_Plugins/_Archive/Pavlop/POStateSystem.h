//
// POStateSystem.h
//
// Copyright 2006-2025 All rights reserved.
//

#import "PO.h"
#import <Lablib/LLStateSystem.h>
#import <Lablib/LLSystemUtil.h>

#define kAlpha          0.2
#define kBeta           2.0
#define kDelayWeighting 0.25
#define kFAProb         0.20
#define kMinLatencyMS   100
#define kMaxLatencyMS   500
#define kProbeOffsetMS  25

extern TrialDesc			trial;

@interface POStateSystem : LLStateSystem {

}

@end

