/*
 *  DisplayUtilities.h
 *  Lablib
 *
 *  Copyright 2003-2026. All rights reserved.
 *
 */

typedef struct {
    double red;
    double green;
    double blue;
} RGBDouble;

typedef struct {
    float red;
    float green;
    float blue;
} RGBFloat;

typedef struct {
	RGBDouble	cardinalGreen;
	RGBDouble	cardinalYellow;
	RGBDouble	equalEnergy;
} ColorPatches;

ColorPatches computeKdlColors(RGBDouble CIEx, RGBDouble CIEy);
