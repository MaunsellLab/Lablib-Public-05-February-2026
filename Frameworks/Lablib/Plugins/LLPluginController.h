//
// LLPluginController.h
// Lablib
//
// Copyright 2005-2026 All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLPluginController : NSWindowController {
    IBOutlet NSTableView    *pluginTable;
}

@property (retain) NSMutableArray *loadedPlugins;
@property (readonly) long numberOfValidPlugins;

- (void)loadPlugins;
- (void)loadPluginsForApplication:(NSString *)appName;
- (void)loadOrUnloadPlugins;
- (void)runDialog;

@end
