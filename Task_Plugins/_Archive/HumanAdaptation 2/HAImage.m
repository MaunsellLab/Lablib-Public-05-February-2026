//
// HAImage.m
// Experiment
//
//  Created by Ping Sun on Tue Oct 10 2006.
//  Copyright (c) 2006. All rights reserved.
//

#import "HAImage.h"
#import <Lablib/LLTextUtil.h>

GLuint				imageTexture = nil;

static NSString *azimuthDegKey = @"azimuthDeg";
static NSString *elevationDegKey = @"elevationDeg";
static NSString *widthDegKey = @"widthDeg";
static NSString *heightDegKey = @"heightDeg";
static NSString *elementSizeDegKey = @"stimulationSizeDeg";

@implementation HAImage

- (double)azimuthDeg {

	return imageStim.azimuthDeg;
}

- (void)bindValuesToKeysWithPrefix:(NSString *)newPrefix;
{
	NSEnumerator *enumerator;
	NSString *key, *prefixedKey;
	
	[self unbindValues];
	prefix = newPrefix;
	[prefix retain];
	
	enumerator = [keys objectEnumerator];
	while ((key = [enumerator nextObject]) != nil) {
		prefixedKey = [LLTextUtil capitalize:key prefix:prefix];
		[self bind:key 
				toObject:[NSUserDefaultsController sharedUserDefaultsController] 
				withKeyPath:[NSString stringWithFormat:@"values.%@", prefixedKey] options:nil];
	}
}

- (NSBitmapImageRep*)bmpImage	{ return bmpRep; }

- (NSString *)description;
{
	return [NSString stringWithFormat:
		@"state: %s azi: %.1f ele: %.1f wid: %.1f hei: %.1f size: %.1f",
		(state ? "\"On\"" : "\"Off\""), imageStim.azimuthDeg, imageStim.elevationDeg, imageStim.widthDeg,
		imageStim.heightDeg, imageStim.stimulationSizeDeg];
}

// We need this to adhere to the LLVisualStimulus protocol, but return zero because we have no direction

- (float)directionDeg;
{
	return 0.0;
}
- (void)discardData
{

// Dump the bitmap
	if(bmpRep)
	{
		[bmpRep release];
		bmpRep = nil;
	}

// Dump the texture
	glDeleteTextures(1, &txID);
	
// Clear the image width & height
	imgWidth = 0.0;
	imgHeight = 0.0;
	
	//[self genImageInfo:@"No Info"];
}

- (void)dealloc
{
	if(glQuad) {
		free(glQuad);
	}
	[self unbindValues];
	[keys release];
	[displays release];
	[super dealloc];
}

- (void)draw
{

// Bail if our image rep is invalid
	if(!bmpRep)
		return;

// Bail out if we have no image data
	if(![bmpRep bitmapData])
		return;

// Shut off depth and face culling
	glDisable(GL_DEPTH_TEST);
	glDisable(GL_CULL_FACE);
// Enable texturing
	glEnable(GL_TEXTURE_RECTANGLE_EXT);
// Make sure we've got the right texture
	glBindTexture(GL_TEXTURE_RECTANGLE_EXT, txID);
	
// Set color so we get full display
	glColor4f(1.0, 1.0, 1.0, 1.0);

	imageStim.stimulationSizeDeg = 1.0;
// Draw it!
	glBegin(GL_QUADS);
		/*glTexCoord2f(0.0, 0.0);								// Lower Left
		glVertex3f(glQuad[0].x, glQuad[0].y, glQuad[0].z);	// Upper Right

		glTexCoord2f(imgWidth, 0.0);						// Lower Right
		glVertex3f(glQuad[1].x, glQuad[1].y, glQuad[1].z);	// Upper Left

		glTexCoord2f(imgWidth, imgHeight);					// Upper Right
		glVertex3f(glQuad[2].x, glQuad[2].y, glQuad[2].z);	// Lower Left

		glTexCoord2f(0.0, imgHeight);						// Upper Left
		glVertex3f(glQuad[3].x, glQuad[3].y, glQuad[3].z);	// Lower Right*/
		glTexCoord2f(0.0, 0.0); 
		glVertex2f(imageStim.azimuthDeg + imageStim.widthDeg/2, imageStim.elevationDeg + imageStim.heightDeg/2);
		glTexCoord2f(imgWidth, 0.0); 
		glVertex2f(imageStim.azimuthDeg - imageStim.widthDeg/2, imageStim.elevationDeg + imageStim.heightDeg/2);
		glTexCoord2f(imgWidth, imgHeight); 
		glVertex2f(imageStim.azimuthDeg - imageStim.widthDeg/2, imageStim.elevationDeg - imageStim.heightDeg/2);
		glTexCoord2f(0.0, imgHeight); 
		glVertex2f(imageStim.azimuthDeg + imageStim.widthDeg/2, imageStim.elevationDeg - imageStim.heightDeg/2);
	glEnd();
	glDisable(GL_TEXTURE_RECTANGLE_EXT);

// Gotta turn this off here, or we die
	glPixelStorei(GL_UNPACK_CLIENT_STORAGE_APPLE, 0);
// Turn all the other stuff back on
	glEnable(GL_DEPTH_TEST);
	glEnable(GL_BLEND);
	glEnable(GL_CULL_FACE);
// Reset the blending function to its previous state
	glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA);
}

- (double)elevationDeg;
{
	return imageStim.elevationDeg;
}

- (void)genQuad
{
	float base = 1.0;
	float depth = 1.0;
	
	float scaledX = base * scaleX;
	float scaledY = base * scaleY;
	
	glQuad = malloc(sizeof(Vector3) * 4);
	
	glQuad[0].x = scaledX;
	glQuad[0].y = scaledY;
	glQuad[0].z = depth;

	glQuad[1].x = -scaledX;
	glQuad[1].y = scaledY;
	glQuad[1].z = depth;

	glQuad[2].x = -scaledX;
	glQuad[2].y = -scaledY;
	glQuad[2].z = depth;

	glQuad[3].x = scaledX;
	glQuad[3].y = -scaledY;
	glQuad[3].z = depth;

}

- (void)getTextureInfo
{
	if([bmpRep hasAlpha])
		bpp = GL_RGBA;
	else
		bpp = GL_RGB;
	
	datatype = GL_UNSIGNED_BYTE;
}

- (ImageStim *)imageStimData;
{	
	return &imageStim;
}

- (id)init
{

	if ((self = [super init]) != nil) {
		keys = [[NSArray arrayWithObjects:azimuthDegKey, elevationDegKey, widthDegKey, 
						heightDegKey,elementSizeDegKey, nil] retain];
	
		//Default checkerboard value
		imageStim.azimuthDeg = 10.0;
		imageStim.elevationDeg = 10.0;
		imageStim.widthDeg = 20.0;
		imageStim.heightDeg = 20.0;
		imageStim.stimulationSizeDeg = 1;
		state = YES;
		
		glClearColor(0.5, 0.5, 0.5, 1.0);						// set the background color
		glShadeModel(GL_FLAT);									// flat shading
		scaleFactor = imageStim.stimulationSizeDeg * 100.0;
		imgWidth = imgHeight = 0.0;
		scaleX = scaleY = 1.0;
		txID = 0;
		[self genQuad];
		ready = NO;
		//[self loadTextureFromFile:@"/Documents/image1.jpg"];
	}
	return self;
}

- (void)initGL
{

	GLuint err = 0;
// Enable texturing
	glEnable(GL_TEXTURE_RECTANGLE_EXT);
// Enable client storage
	glPixelTransferf(GL_RED_BIAS, 0.0);
	glPixelTransferf(GL_GREEN_BIAS, 0.0);
	glPixelTransferf(GL_BLUE_BIAS, 0.0);
	glPixelStorei(GL_UNPACK_CLIENT_STORAGE_APPLE, 1);
	glPixelStorei(GL_UNPACK_ROW_LENGTH, imgWidth);
// Generate a texture ID
	glGenTextures(1, &txID);
// Bind to our newly created texture ID
	glBindTexture(GL_TEXTURE_RECTANGLE_EXT, txID);
// Specify the texture
	glTexImage2D(GL_TEXTURE_RECTANGLE_EXT, 0, bpp, imgWidth, imgHeight, 0, GL_RGB, datatype, [bmpRep bitmapData]);
	err = glGetError();
	if(err)
	{
		NSLog(@"WARNING: OpenGL Error 0x%x while loading texture with glTexImage2D().", err);
		[self discardData];
		ready = NO;
		return;
	}
// Rebuild our geometry to match the texture
	[self genQuad];
	ready = YES;
}

- (void)loadTextureFromFile:(NSString*)filePath;
{

// First, deallocate any image reps we might have.
	if(bmpRep)
	{
		[bmpRep release];
// We also need to delete our texture ID
		glDeleteTextures(1, &txID);
	}
	if(!filePath)
		return;
// Get raw bitmap data from the NSImage
	bmpRep = [[NSBitmapImageRep imageRepWithContentsOfFile:filePath] retain];
// Set the image height & width for convenience
	imgWidth = [bmpRep size].width;
	imgHeight = [bmpRep size].height;
//[self genImageInfo:[filePath lastPathComponent]];
// Set our scaling factors
	scaleX = imgWidth / scaleFactor;
	scaleY = imgHeight / scaleFactor;
	NSLog(@"Image: %d x %d", imgWidth, imgHeight);
	[self getTextureInfo];
// Run through our initialization routine
	[self initGL];	
}

- (void)setDisplays:(LLDisplays *)newDisplays displayIndex:(long)index {
	
	[newDisplays retain];
	if (displays != nil) {
		[displays release];
	}
    displays = newDisplays;
	displayIndex = index;
}

- (void)setAzimuthDeg:(double)azimuth {

	imageStim.azimuthDeg = azimuth;
}

- (void)setAzimuthDeg:(float)aziDeg elevationDeg:(float)eleDeg;
{
    imageStim.azimuthDeg = aziDeg;
    imageStim.elevationDeg = eleDeg;
}

// We need this to adhere to the protocol, but we don't have any orientation so we do nothing

- (void)setDirectionDeg:(float)newOrientation;
{
}

- (void)setElevationDeg:(double)elevation {

	imageStim.elevationDeg = elevation;
}

- (void)setImageStim:(NSString *)imageFile;
{

	[self loadTextureFromFile:imageFile];
}

- (void)setWidthDeg:(double)width {

	imageStim.widthDeg = width;
}

- (void)setWidthDeg:(double)widDeg heightDeg:(double)heiDeg;
{
    imageStim.widthDeg = widDeg;
    imageStim.heightDeg = heiDeg;
}

- (void)setHeightDeg:(double)height {

	imageStim.heightDeg = height;
}

- (void)setStimulationSizeDeg:(double)size {
	
	imageStim.stimulationSizeDeg = size;
}

- (void)store;
{
	baseImageStim = imageStim;
}

- (void)restore;
{
	imageStim = baseImageStim;
}

- (void)setFrame:(NSNumber *)frameNumber;
{
}

- (void)setImageData:(ImageStim)newImageStim;
{
	imageStim = newImageStim;
}
	
- (void)setState:(BOOL)newState {

	state = newState;
}

- (BOOL)state {

	return state;
}

- (void)unbindValues;
{
	NSEnumerator *enumerator;
	NSString *key;
	
	if (prefix != nil) {
		enumerator = [keys objectEnumerator];
		while ((key = [enumerator nextObject]) != nil) {
			[self unbind:key];
		}
		[prefix release];
		prefix = nil;
	}
}

- (double)widthDeg;
{
	return imageStim.widthDeg;
}

- (double)heightDeg;
{
	return imageStim.heightDeg;
}

- (double)stimulationSizeDeg;
{
	return imageStim.stimulationSizeDeg;
}

@end


