//
//  HAFont.h
//
//  Created by Ping Sun on Tue Jan 24 2006.
//  Copyright (c) 2006. All rights reserved.
//

#import <Lablib/LLVisualStimulus.h>
#import <Lablib/LLDisplays.h>
#include <OpenGL/gl.h>
#include <OpenGL/glu.h>
#include <OpenGL/glext.h>

typedef struct {
	double	azimuthDeg;		// Center of letter 
	double	elevationDeg;	// Center of letter 
	double	letterSizePix;	// size of each letter
} Letter;

#define		kMaxChar		96
#define		kFontSizePix	40
#define kLLFontEventDesc\
	{{@"double", @"azimuthDeg", 1, offsetof(Letter, azimuthDeg)},\
	{@"double", @"elevationDeg", 1, offsetof(Letter, elevationDeg)},\
	{@"double", @"letterSizePix", 1, offsetof(Letter, letterSizePix)},\
	{nil}}

@interface HAFont : LLVisualStimulus {
	
	//NSArray			*keys;
	//NSString		*prefix;
	//BOOL			state;
	Letter			letter;
	GLuint			base;
    unsigned char 	*data[kMaxChar];
    NSFont			*font;
    size_t			height[kMaxChar];
    size_t			max_height;
    size_t			max_width;
    size_t			width[kMaxChar];
    unsigned int    x_offset[kMaxChar];
	//LLDisplays		*displays;
	//long			displayIndex;
	double			colorAlpha;
}

- (void)initFont:(NSString *)fontname fontSize:(double)sizePix;
- (double)azimuthDeg;
- (void)bindValuesToKeysWithPrefix:(NSString *)newPrefix;
- (void)drawLetter:(char)ch context:(CGContextRef)cg_context azimuthDeg:(float)xpos elevationDeg:(float)ypos
            withFont:(const char *)fontname size:(double)size;
- (void)writeString:(NSString *)s;
- (void)convertBitmap:(long)number;
- (void)draw;
- (void)setDisplays:(LLDisplays *)newDisplays displayIndex:(long)index;
- (double)elevationDeg;
- (void)setAzimuthDeg:(double)azimuth;
- (void)setElevationDeg:(double)elevation;
- (void)setFontSizePix:(double)size;
- (void)setState:(int)state;
- (int)state;
- (Letter *)letterData;
- (void)unbindValues;

@end

