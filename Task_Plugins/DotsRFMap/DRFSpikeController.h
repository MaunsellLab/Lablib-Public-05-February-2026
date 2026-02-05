//
// DRFSpikeController.h
// DotsRFMap
//
// Copyright 2006-2012. All rights reserved.
//

#import "DRF.h"
#import <Lablib/LLScrollZoomWindow.h>
#import <LablibMatlab/LLMatlabEngine.h>

@interface DRFSpikeController : LLScrollZoomWindow {

}

@property (strong) LLMatlabEngine *matlabEngine;

@end

