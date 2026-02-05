//
//  LLVisualStimParams.h
//  Lablib
//  Parameters for visual stim lists
//
//  Created by John Maunsell on 05/04/2022.
//  Copyright 2005-2023 All rights reserved.
//

@import AppKit;

@interface LLVisualStimParams : NSObject {

}

@property long onFrame;
@property long offFrame;
@property float azimuthDeg;
@property float elevationDeg;
@property float contrast;
@property float directionDeg;
@property float spatialPhaseDeg;
@property float temporalFreqHz;

@end
