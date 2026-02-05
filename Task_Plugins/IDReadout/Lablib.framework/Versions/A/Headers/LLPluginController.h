//
//  LLPluginController.h
//  Lablib
//
//  Created by John Maunsell on 12/31/05.
//  Copyright 2005-2023 All rights reserved.
//

@import AppKit;

#define    kUseLLDataDevices

//#ifdef kUseLLDataDevices
//#define kLLPluginVersion    4200
//#else
//#define kLLPluginVersion    4201
//#endif

@interface LLPluginController : NSWindowController {
    IBOutlet NSTableView    *pluginTable;
}

@property (retain) NSMutableArray *enabled;
@property (retain) NSMutableArray *loadedPlugins;
@property (retain) NSMutableArray *validTaskPlugins;  // list of all task plugins Classes
@property (readonly) long numberOfValidPlugins;

- (void)loadPlugins;
- (void)loadPluginsForApplication:(NSString *)appName;
- (void)loadOrUnloadPlugins;
- (void)runDialog;
- (IBAction)dialogDone:(id)sender;

@end
