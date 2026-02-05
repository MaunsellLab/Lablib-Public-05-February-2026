//
//  HAImage.h
//
//  Created by Ping Sun on Tue Oct 10 2006.
//  Copyright (c) 2006. All rights reserved.
//

#import <Lablib/LLVisualStimulus.h>
#import <Lablib/LLDisplays.h>
#include <OpenGL/gl.h>
#include <OpenGL/glu.h>
#include <OpenGL/glext.h>
#import <QuartzCore/QuartzCore.h>

typedef struct
{
	float x, y, z;
} Vector3;

typedef struct {
	double	azimuthDeg;		// Center of stimulation 
	double	elevationDeg;	// Center of stimulation 
	double	widthDeg;		// Width of drawing  (not in the image)
	double	heightDeg;		// Height of drawing  (not in the image)
	double	stimulationSizeDeg;	// Width of each element
} ImageStim;


@interface HAImage : LLVisualStimulus {
	
	ImageStim			imageStim;
	ImageStim			baseImageStim;
	NSImage				*currentImage;
	double				azimuthDeg;
	double				elevationDeg;
	NSBitmapImageRep	*bmpRep;
	Vector3				*glQuad;
	long				imgWidth;
	long				imgHeight;
	float				scaleX;
	float				scaleY;
	float				scaleFactor;
	GLuint				txID;
	GLenum				pixfmt;
	GLenum				bpp;
	GLenum				datatype;
	BOOL				ready;
}

- (double)azimuthDeg;
- (NSBitmapImageRep*)bmpImage;
- (void)bindValuesToKeysWithPrefix:(NSString *)newPrefix;
- (void)discardData;
- (void)draw;
- (double)elevationDeg;
//- (void)erease;
- (void)genQuad;
- (void)getTextureInfo;
- (double)heightDeg;
- (ImageStim *)imageStimData;
- (void)initGL;
- (void)loadTextureFromFile:(NSString*)filePath;
- (void)restore;
- (void)setAzimuthDeg:(double)azimuth;
- (void)setDisplays:(LLDisplays *)newDisplays displayIndex:(long)index;
- (void)setElevationDeg:(double)elevation;
- (void)setImageStim:(NSString *)imageFile;
- (void)setWidthDeg:(double)width;
- (void)setWidthDeg:(double)widDeg heightDeg:(double)heiDeg;
- (void)setHeightDeg:(double)height;
- (void)setStimulationSizeDeg:(double)size;
- (void)setImageData:(ImageStim)newImageStim;
- (double)stimulationSizeDeg;
- (void)store;
- (void)setState:(BOOL)newState;
- (BOOL)state;
- (void)unbindValues;
- (double)widthDeg;

@end

