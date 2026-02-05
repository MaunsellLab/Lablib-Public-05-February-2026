//
// LLPluginController.m
// Lablib
//
// Copyright 2005-2026 All rights reserved.
//

#import <AppKit/AppKit.h>

#import <Lablib/LLPluginController.h>
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLSystemUtil.h>

#define kPluginDisableKey  @"LLPluginDisable"

@interface LLPluginController()

@end

NSMutableArray *enabled;
NSMutableArray *validTaskPlugins;  // list of all task plugins Classes

@implementation LLPluginController

- (IBAction)dialogDone:(id)sender;
{
    [NSApp stopModal];
}

- (instancetype)init;
{
    if ((self = [super initWithWindowNibName:@"LLPluginController"]) != nil) {
        enabled = [[NSMutableArray alloc] init];
        validTaskPlugins = [[NSMutableArray alloc] init];
        _loadedPlugins = [[NSMutableArray alloc] init];
    }
    return self;
}
    
// Read all plugins from the Resource/Plugins folder in Knot
- (void)loadPlugins;
{
    [self loadPluginsForApplication:[NSBundle mainBundle].infoDictionary[@"CFBundleExecutable"]];
}

// Loading the application's plugins is generally done at launch time. This method creates a list of all the
// taskPlugins it can find in the plugins folder, and then calls loadOrUnloadPlugins to load the enabled ones

- (void)loadPluginsForApplication:(NSString *)appName;
{
    NSBundle *theBundle;

    NSMutableArray *pluginPaths = [[NSMutableArray alloc] init];
    NSString *pluginsDirectoryPath = [[NSBundle mainBundle] builtInPlugInsPath];
    NSArray<NSString *> *contentsOfPluginsDirectory =
                    [[NSFileManager defaultManager] contentsOfDirectoryAtPath:pluginsDirectoryPath  error:nil];
    for (NSString *pluginPath in contentsOfPluginsDirectory) {
        if ([pluginPath.pathExtension isEqualToString:@"plugin"]) {
            [pluginPaths addObject:[pluginsDirectoryPath stringByAppendingPathComponent:pluginPath]];
        }
    }
    [validTaskPlugins removeAllObjects];
    for (NSString *thePath in pluginPaths) {
        if ((theBundle = [NSBundle bundleWithPath:thePath]) != nil) {
            Class theClass = theBundle.principalClass;
            if ([theClass isSubclassOfClass:[LLTaskPlugIn class]]) {
                [validTaskPlugins addObject:theClass];
            }
        }
    }
    [self loadOrUnloadPlugins];
}

// Make the loaded plugins correspond the the entries in validPlugin that are enabled.  This is called from
// loadPluginsForApplication, but is also called when using the plugin manager to change which plugins are enabled

- (void)loadOrUnloadPlugins;
{
    long index, pIndex;
    BOOL disabled;
    NSString *validName;
    Class theClass;
    LLTaskPlugIn *thePlugin;

    for (index = 0; index < validTaskPlugins.count; index++) {
        theClass = validTaskPlugins[index];
        validName = theClass.className;
        for (pIndex = 0, thePlugin = nil; pIndex < self.loadedPlugins.count; pIndex++) {
            thePlugin = self.loadedPlugins[pIndex];
            if ([thePlugin.className isEqualToString:validName]) {
                break;
            }
            else {
                thePlugin = nil;
            }
        }
        disabled = [[NSUserDefaults standardUserDefaults] boolForKey:
                                        [NSString stringWithFormat:@"%@%@", kPluginDisableKey, validName]];
        if (disabled && thePlugin != nil) {
            [self.loadedPlugins removeObject:thePlugin];
        }
        if (!disabled && thePlugin == nil) {
            [self.loadedPlugins addObject:[[theClass alloc] init]];
        }
    }
}

- (int)numberOfRowsInTableView:(NSTableView *)tableView;
{
    return (int)validTaskPlugins.count;
}

- (void)runDialog;
{
    BOOL disabled;
    long index;
    NSNumber *theNumber;
    LLTaskPlugIn *thePlugin;
    NSString *pluginName;

// Create an array "enabled" the marks whether each plugin is enabled.  This
// array is updated by the user.  Only when the dialog is done do we check 
// the contents of this array to load or unload plugins
    
    [enabled removeAllObjects];
    for (index = 0; index < validTaskPlugins.count; index++) {
        thePlugin = validTaskPlugins[index];
        pluginName = thePlugin.className;
        disabled = [[NSUserDefaults standardUserDefaults] boolForKey:
                                [NSString stringWithFormat:@"%@%@", kPluginDisableKey, pluginName]];
        enabled[index] = [NSNumber numberWithBool:!disabled];
    }
    [pluginTable reloadData];
    [NSApp runModalForWindow:self.window];
    [self.window orderOut:self];

    // When the dialog is done we update the entries in deafults.  These will then
    // be used by loadOrUnloadPlugin to update which plugins are loaded
    for (index = 0; index < validTaskPlugins.count; index++) {
        thePlugin = validTaskPlugins[index];
        pluginName = thePlugin.className;
        theNumber = enabled[index];
        [[NSUserDefaults standardUserDefaults] setBool:!theNumber.boolValue  forKey:[NSString stringWithFormat:@"%@%@",
                    kPluginDisableKey, pluginName]];
    }
    [self loadOrUnloadPlugins];
}

- (long)numberOfValidPlugins;
{
    return validTaskPlugins.count;
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{
    LLTaskPlugIn *thePlugin;

    NSParameterAssert(row >= 0 && row < validTaskPlugins.count);
    thePlugin = validTaskPlugins[row];
    if ([tableColumn.identifier isEqual:@"name"]) {
        return ([thePlugin className]);
    }
    else if ([tableColumn.identifier isEqual:@"enable"]) {
        return enabled[row];
    }
    return @"";
}

// This method is called when the user has put a new entry in the table.  We need to 
// validate all changes and update the LLDataAssignment and associated NSData objects.

- (void)tableView:(NSTableView *)aTableView setObjectValue:(id)anObject 
                    forTableColumn:(NSTableColumn *)aTableColumn row:(int)rowIndex;
{
    NSParameterAssert(rowIndex >= 0 && rowIndex < [validTaskPlugins count]);
    if ([aTableColumn.identifier isEqual:@"enable"]) {
        enabled[rowIndex] = anObject;
    }
}

// Functions

NSInteger sortPluginsByName(id desc1, id desc2, void *context)
{
    LLTaskPlugIn *plugin1, *plugin2;

    plugin1 = desc1;
    plugin2 = desc2;
    return [plugin1.className compare:plugin2.className options:NSCaseInsensitiveSearch];
}

@end
