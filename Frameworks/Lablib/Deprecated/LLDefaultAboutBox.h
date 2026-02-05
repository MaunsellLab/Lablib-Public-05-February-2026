//  LLDefaultAboutBox.h
//
//  Created by John Maunsell on Wed May 05 2004.
//  Copyright 2004-2021. All rights reserved.
//

@import AppKit;

@interface LLDefaultAboutBox : NSWindowController {

@protected
	IBOutlet NSTextField	*copyrightField;	
	IBOutlet NSTextField	*executableField;	
	IBOutlet NSTextField	*lablibField;	
	IBOutlet NSTextField	*lablibITC18Field;	
	IBOutlet NSTextField	*versionField;	
}

@end
