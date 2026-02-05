//
//  LLSettingsLegacy.m
//  Lablib
//
//  Created by John Maunsell on Sun Jun 06 2021.
//  Copyright 2021-2022. All rights reserved.

/*
Support for converting old-style settings files into new-style settings files.
*/

#import <Lablib/LLSettingsLegacy.h>
#import <Lablib/LLSystemUtil.h>

#define kActiveSettings     @"LLActiveSettings"
#define kPreferencesPath    [NSString stringWithFormat:@"%@/Library/Preferences", NSHomeDirectory()]
#define kLLSettingsPath     @"/Library/Application Support/Knot/Settings"

@interface LLSettingsLegacy()
@property (retain) NSString         *baseDomain;
@property (retain) NSDictionary     *legacyDictionary;
@property (retain) NSBundle         *plugin;
@property IBOutlet NSBox            *pluginBox;
@property IBOutlet NSButton         *pluginDeleteButton;
@property IBOutlet NSButton         *pluginLoadButton;
@property (retain) NSString         *pluginName;
@property IBOutlet NSTableView      *pluginSettingsTable;
@property (retain) NSString         *prefix;
@property (retain) NSString         *settingsDomain;
@end

@implementation LLSettingsLegacy

- (IBAction)deleteSettings:(id)sender;
{
    NSAlert *theAlert = [[NSAlert alloc] init];
    theAlert.messageText = self.className;
    [theAlert setInformativeText:
     NSLocalizedString(@"Really delete settings? This operation cannot be undone.", nil)];
    [theAlert addButtonWithTitle:NSLocalizedString(@"Delete", @"Common Delete")];
    [theAlert addButtonWithTitle:NSLocalizedString(@"Cancel", @"Common Cancel")];
    [theAlert beginSheetModalForWindow:self.window completionHandler:^(NSInteger result) {
        long row;
        NSString *fileName, *settingsFileName;
        NSDirectoryEnumerator *dirEnum;
        switch (result) {
            case NSAlertFirstButtonReturn:                    // DELETE the settings
                row = self.pluginSettingsTable.selectedRow;            // row to delete
                NSLog(@"Deleting %@", [self pathToFile:self.settingsFileNames[row]]);
                settingsFileName = [NSString stringWithFormat:@"%@.%@",
                                    self.baseDomain, self.settingsFileNames[row]];
                dirEnum = [[NSFileManager defaultManager] enumeratorAtPath:kPreferencesPath];
                while ((fileName = [dirEnum nextObject])) {
                    if ([fileName hasPrefix:settingsFileName]) {
                        [[NSFileManager defaultManager] removeItemAtPath:
                         [NSString stringWithFormat:@"%@/Library/Preferences/%@", NSHomeDirectory(), fileName]
                         error:nil];
                    }
                    [dirEnum skipDescendents];                // don't go into any directories
                }
                [self.settingsFileNames removeObjectAtIndex:row];//  and their name
                [self.pluginSettingsTable reloadData];                    // update table display
                break;
            case NSAlertSecondButtonReturn:                 // CANCEL the deletion
            default:
                break;
        }
    }];
}

- (instancetype)initForPlugin:(NSBundle *)thePlugin prefix:(NSString *)thePrefix;
{
    if ((self = [super initWithWindowNibName:@"LLSettingsLegacy"]) == nil) {
        return nil;
    }
    NSLog(@"LLSettingsLegacy: Initializing for %@", thePrefix);
    [self window];
    self.plugin = thePlugin;
    self.prefix = thePrefix;
    self.pluginName = [self.plugin objectForInfoDictionaryKey:@"CFBundleExecutable"];
    self.pluginBox.title = [NSString stringWithFormat:@"%@ Specific Settings", self.pluginName];
    self.baseDomain = [NSString stringWithFormat:@"org.lablib.knot.%@", self.pluginName];
    self.windowFrameAutosaveName = @"LLPluginSettings";
    [self.window makeFirstResponder:self.pluginSettingsTable];
    self.settingsFileNames = [[NSMutableArray alloc] init];
    [self loadSettingsFileNames];
    if (self.settingsFileNames.count > 0) {
        self.
        self.settingsDomain = [self pathToDomain:self.settingsFileNames[0]];
        [[NSUserDefaults standardUserDefaults] setPersistentDomain:@{kActiveSettings:self.settingsDomain}
                                                                        forName:self.baseDomain];
    }
    return self;
}

- (IBAction)loadSettings:(id)sender;
{
    NSLog(@"loadSettings stub");
    if (self.pluginSettingsTable.selectedRow < 0) {
        return;
    }
    NSString *settingsName = self.settingsFileNames[self.pluginSettingsTable.selectedRow];
    NSLog(@"Loading dictionary from %@", settingsName);
    self.settingsDomain = [self pathToDomain:settingsName];
    [[NSUserDefaults standardUserDefaults] setPersistentDomain:@{kActiveSettings:self.settingsDomain}
                                                forName:self.baseDomain];
    self.legacyDictionary = [[NSUserDefaults standardUserDefaults] persistentDomainForName:self.settingsDomain];
}

// Previously settings files were stored as .plists in Preferences using names like org.lablib.knot.Staircase.Animal 1.plist
// We are switching over to saving the settings in /Library/Application Support/Knot/Settings, and storing the entire
// grouping of settings for all plugins as a dictionary that can completely overwrite the current settings.
//
// For now, we return a list of file names that is the union of valid files in the two places. We always will create
// or update in the new format, but allow people to read in old settings to make the transfer.  When old values are
// read in, existing values are added to, and not overwritten except in the case of explicit overlap.

- (void)loadSettingsFileNames;
{
    NSString *fileName;
    NSArray *pathComponents;
    NSDirectoryEnumerator *dirEnum;
    NSFileManager *fileManager = [NSFileManager defaultManager];

    [self.settingsFileNames removeAllObjects];
    dirEnum = [fileManager enumeratorAtPath:kPreferencesPath];
    while ((fileName = [dirEnum nextObject])) {
        if ([fileName hasPrefix:self.baseDomain]) {
            pathComponents = [fileName componentsSeparatedByString:@"."];
            if ([[fileName stringByDeletingPathExtension] isEqualToString:self.baseDomain]) {
                continue;                                           // avoid the base settings plist file
            }
            if ([pathComponents[pathComponents.count - 1] isEqualToString:@"plist"]) {
                [self.settingsFileNames addObject:pathComponents[pathComponents.count - 2]];
            }
        }
        [dirEnum skipDescendents];                // don't go into any directories
    }
}

- (int)numberOfRowsInTableView:(NSTableView *)tableView;
{
    return (int)self.settingsFileNames.count;
}

- (IBAction)ok:(id)sender;
{
    [NSApp stopModal];
}

- (NSString *)pathToDomain:(NSString *)name;
{
    return [NSString stringWithFormat:@"%@/Library/Preferences/%@.%@", NSHomeDirectory(), self.baseDomain, name];
}

- (NSString *)pathToFile:(NSString *)name;
{
    return [NSString stringWithFormat:@"%@.plist", [self pathToDomain:name]];
}

- (BOOL)selectionShouldChangeInTableView:(NSTableView *)aTableView;
{
    BOOL allow = allowNextSelectionChange;

    allowNextSelectionChange = YES;
    return allow;
}

- (NSDictionary *)selectSettings;
{
    long settingsIndex;
    NSString *pName;

    if (self.settingsFileNames.count == 0 || self.settingsDomain == nil) {
        return nil;
    }
    // Load the array of names with all candidate files
    [self loadSettingsFileNames];
    [self.pluginSettingsTable reloadData];                                 // make sure number of rows is up to date
    pName = [self.settingsDomain componentsSeparatedByString:@"."].lastObject;
    settingsIndex = [self.settingsFileNames indexOfObject:pName];
    if (settingsIndex != NSNotFound) {
        [self.pluginSettingsTable selectRowIndexes:[NSIndexSet indexSetWithIndex:settingsIndex] byExtendingSelection:NO];
        [self.pluginSettingsTable scrollRowToVisible:settingsIndex];
    }
    [NSApp runModalForWindow:self.window];
    [self.window orderOut:self];
    return self.legacyDictionary;
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{
    return self.settingsFileNames[row];
}

// Don't let user change any names

- (BOOL)tableView:(NSTableView *)tableView shouldEditTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row;
{
    return NO;
}

@end
