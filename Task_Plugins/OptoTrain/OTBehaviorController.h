//
// OTBehaviorController.h
// OptoTrain
//
// Copyright 2016-2026 All rights reserved.
//

#import "OT.h"
#import <Lablib/LLWindowController.h>
#import <Lablib/LLHistView.h>
#import <Lablib/LLViewScale.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLStandardDataEvents.h>

#define kEOTs	    (kEOTIgnored + 1)				// Plot EOT types up to ignored, + 1 for probes
#define kMaxRTMS    1000

@interface OTBehaviorController : LLWindowController {

}

@end
