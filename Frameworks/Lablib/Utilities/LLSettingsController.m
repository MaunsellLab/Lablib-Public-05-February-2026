//
// LLSettingsController.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.

/*
Support is provided for a dialog that allows the creation, deletion, selection and
renaming of different settings. Because settings affect all operations, this dialog
is task-modal, and should only be accessed when no task is running.  Any dialog containing
entries from the NSUserDefaults should be closed before calling this dialog, because their
contents will be stale after any changes.  Because these routines can change the contents of
 NSUserDefaults, anything that displays values from NSUserDefaults (e.g., dialogs) should
 be loaded fresh each time they appear.

The way we switch preferences in and out is by loading and removing them from the application
defaults domain.  We could add and remove domains, but the problem with this is that when
defaults are written they always go into the application domain.  That means that nothing
is saved into any additional domain (settings file) that we try to maintain.
 
 The settings files are kept in /Library/Application Support/Knot/Settings.  We also allow
 for task specific settings files, which appear on the right side of the settings dialog.
 This files only affect the settings for the currently active task.  They are intended to
provide a quick and easy way to switch between different testing modes of a give plugin
 without having to load Knot-wide setting files,
*/

#import <Lablib/LLSettingsController.h>
#import <Lablib/LLSystemUtil.h>

typedef NS_ENUM(long, SettingsType) {kAppType, kPluginType, kSettingsTypes};

#define kLLActivePluginSettingsKey  @"LLActivePluginSettings"
#define kSettingsPath               @"/Library/Application Support/Knot/Settings"
#define kSummaryCountsDateKey       @"SummaryCountsDate"

NSMutableArray *fileNames[kSettingsTypes];
NSTableView *settingsTables[kSettingsTypes];

@interface LLSettingsController()

@property BOOL                      allowNextSelectionChange;
@property (retain) NSMutableArray   *appFileNames;

@property (retain) NSBundle         *plugin;
@property (retain) NSString         *prefix;
@property (retain) NSMutableArray   *pluginFileNames;
@property IBOutlet NSButton         *appDeleteButton;
@property IBOutlet NSButton         *appDuplicateButton;
@property IBOutlet NSTableView      *appSettingsTable;
@property IBOutlet NSBox            *pluginBox;
@property IBOutlet NSButton         *pluginDeleteButton;
@property IBOutlet NSButton         *pluginNewButton;
@property IBOutlet NSButton         *pluginDuplicateButton;
@property IBOutlet NSTableView      *pluginSettingsTable;
@property (retain) NSLock           *settingsLock;
@end

@implementation LLSettingsController

- (IBAction)apply:(id)sender;
{
    [NSApp stopModal];
    [self.settingsLock lock];
    [self loadSettingsOfType:kAppType];
    [self loadSettingsOfType:kPluginType];
    [self.settingsLock unlock];
    [[NSNotificationCenter defaultCenter] postNotificationName:kLLSettingsChangedKey object:nil];

    // If there is a subject number, check whether the run times should be reset.
    NSNumber *theNumber = [[NSUserDefaults standardUserDefaults] objectForKey:kLLSubjectNumberKey];
//    NSNumber *theNumber = [[NSUserDefaults standardUserDefaults]
//                           objectForKey:[NSString stringWithFormat:@"%@SubjectNumber", self.prefix]];
    if (theNumber != nil) {
        [self checkRunTimes:[theNumber longValue]];
    }
}

- (void)checkRunTimes:(long)subjectNumber;
{
    double timeNow = [NSDate timeIntervalSinceReferenceDate];
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    double timeStored = [defaults floatForKey:[NSString stringWithFormat:@"%@LastRunTime%ld", self.prefix, subjectNumber]];
    if (timeNow - timeStored >= 12 * 60 * 60) {                 // More than 12 h ago (or timeStored nil)?
        [defaults setFloat:0 forKey:[NSString stringWithFormat:@"%@MinRunTime%ld", self.prefix, subjectNumber]];
        [defaults setFloat:0 forKey:[NSString stringWithFormat:@"%@TotalRunTime%ld", self.prefix, subjectNumber]];
        [defaults setFloat:[NSDate timeIntervalSinceReferenceDate]
                                forKey:[NSString stringWithFormat:@"%@LastRunTime%ld", self.prefix, subjectNumber]];
    }
}

// Take the steps needed when an LLTaskPlugin activates
- (void)configureForPlugin:(NSBundle *)thePlugin prefix:(NSString *)thePrefix;
{
    self.prefix = thePrefix;
    self.plugin = thePlugin;
    NSString *pluginName = [self.plugin objectForInfoDictionaryKey:@"CFBundleExecutable"];
    self.pluginBox.title = [NSString stringWithFormat:@"%@ Specific Settings for %@", pluginName,
                            [[NSUserDefaults standardUserDefaults] stringForKey:kLLActiveAppSettingsKey]];
    [[NSUserDefaults standardUserDefaults] registerDefaults:[self userDefaultsDict]];
}

- (BOOL)createNewSettingsFile:(SettingsType)type name:(NSString *)name contents:(NSDictionary *)settingsDict;
{
    NSError *error;
    NSMutableDictionary *appSettingsDict;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    BOOL result = NO;
    NSString *errorStr, *thePath;
    
    if (type == kAppType) {
        if (settingsDict == nil) {
            appSettingsDict = [NSMutableDictionary dictionaryWithDictionary:[defaults dictionaryRepresentation]];
        }
        else {
            appSettingsDict = [NSMutableDictionary dictionaryWithDictionary:settingsDict];
        }
        [defaults setObject:name forKey:kLLActiveAppSettingsKey];
        [appSettingsDict setObject:name forKey:kLLActiveAppSettingsKey];
        thePath = [self pathSelectedForType:kAppType name:name];
        result = [appSettingsDict writeToURL:[NSURL fileURLWithPath:thePath isDirectory:NO] error:&error];
    }
    else if (type == kPluginType) {
        [defaults setObject:name forKey:kLLActivePluginSettingsKey];
        NSMutableDictionary *pluginSettingsDict =
                                        [NSMutableDictionary dictionaryWithDictionary:[self extractPluginSettings]];
        thePath = [self pathSelectedForType:type name:name];
        result = [pluginSettingsDict writeToURL:
                [NSURL fileURLWithPath:thePath isDirectory:NO] error:&error];
    }
    if (!result) {
        if ((type == kAppType) ||(type == kPluginType)) {
            errorStr = [NSString stringWithFormat:@"Failed to create new settings file \"%@\": \"%@\"", thePath, 
                        error.userInfo[@"NSUnderlyingError"]];
        }
        else {
            errorStr = @"Failed to create new settings file: Unrecognized file type";
        }
        [LLSystemUtil runAlertPanelWithMessageText:@"LLSettingsController" informativeText:errorStr];
    }
    return result;
}

// When we read or update the time since the last day count read, we need to do it separately for Knot and each
// of the task plugins. For that, we prefix the animal-suffixed key.
- (NSString *)dateSubjectIDKey:(NSString *)settingsKey forApp:(BOOL)forApp;
{
    NSMutableString *theKey;
    
    long subjectNumber = [[NSUserDefaults standardUserDefaults] integerForKey:kLLSubjectNumberKey];
    if (forApp) {
        theKey = [NSMutableString stringWithFormat:@"KN%@%ld", settingsKey, subjectNumber];
    }
    else {
        theKey = [NSMutableString stringWithFormat:@"%@%ld", settingsKey, subjectNumber];
        if (self.currentTaskPrefix != nil) {
            [theKey insertString:self.currentTaskPrefix atIndex:0];
        }
    }
    return theKey;
}

- (void)dealloc;
{
    [self removeObserver:self forKeyPath:@"window.firstResponder"];
}

- (IBAction)deleteSettings:(id)sender;
{
    if (sender != self.appDeleteButton && sender != self.pluginDeleteButton) {
        return;
    }
    SettingsType type = (sender == self.appDeleteButton) ? kAppType : kPluginType;
    NSAlert *theAlert = [[NSAlert alloc] init];
    if (type == kAppType && fileNames[type].count <= 1) {
        [theAlert setInformativeText:@"You must have at least one application settings file."];
        [theAlert addButtonWithTitle:NSLocalizedString(@"OK", @"Common OK")];
        [theAlert beginSheetModalForWindow:self.window completionHandler:^(NSInteger result) {}];
        return;
    }
    long row = settingsTables[type].selectedRow;         // row to delete
    NSString *fileName = fileNames[type][row];
    [theAlert setInformativeText:[NSString stringWithFormat:
                                  @"Really delete ""%@""? This operation cannot be undone.", fileName]];
    [theAlert addButtonWithTitle:NSLocalizedString(@"Delete", @"Common Delete")];
    [theAlert addButtonWithTitle:NSLocalizedString(@"Cancel", @"Common Cancel")];
    [theAlert beginSheetModalForWindow:self.window completionHandler:^(NSInteger result) {
        if (result == NSAlertFirstButtonReturn) {
            NSFileManager *fM = [NSFileManager defaultManager];
            [fM removeItemAtPath:[self pathSelectedForType:type name:fileName] error:nil];
            if (type == kAppType) {
                for (NSString *pluginFileName in self.pluginFileNames) {
                    NSError *error;
                    NSString *pluginPath = [kSettingsPath stringByAppendingFormat:@"/%@/%@.%@.settings",
                                                                                self.prefix, fileName, pluginFileName];
                    [fM removeItemAtPath:pluginPath error:&error];
                }
                [self.pluginFileNames removeAllObjects];
            }
            [fileNames[type] removeObjectAtIndex:row];              // must remove name for createNewSettingsFile
            [settingsTables[type] reloadData];                      // update table display
            if (type == kAppType) {
                [self getPluginSettingsFileNames];                  // update plugin file name list
                [self.pluginSettingsTable reloadData];
            }
            [self validateButtons:type];
        }
    }];
}

// Create a new settings file by duplicating an existing on.  For application settings, it will contain the
// current settings.  For plugin settings, it will include the default settings for the plugin

- (IBAction)duplicateSettings:(id)sender;
{
    if (sender != self.appDuplicateButton && sender != self.pluginDuplicateButton) {
        return;
    }
    SettingsType type = (sender == self.appDuplicateButton) ? kAppType : kPluginType;
    // If the requested name exists, add a number after it to make a unique name
    NSString *oldName = fileNames[type][settingsTables[type].selectedRow];
    NSString *newName = oldName;
    for (long count = 1; [fileNames[type] containsObject:newName]; count++) {
        newName = [NSString stringWithFormat:@"%@ %ld", oldName, count];
    }
    // create the new settings file
    if (![self createNewSettingsFile:type name:newName contents:nil]) {
        return;
    }
    [fileNames[type] addObject:newName];                // add the new name to the list of settings names
    // if the new file is an app file, duplicate all its plugin settings files as well.  These will all be
    // listed in the pluginFileNames array
    if (type == kAppType) {
        NSFileManager *fM = [NSFileManager defaultManager];
        for (NSString *fileName in self.pluginFileNames) {
            NSError *error;
            NSString *pluginPath = [kSettingsPath stringByAppendingFormat:@"/%@/", self.prefix];
            NSString *oldPath = [pluginPath stringByAppendingFormat:@"%@.%@.settings", oldName, fileName];
            NSString *newPath = [pluginPath stringByAppendingFormat:@"%@.%@.settings", newName, fileName];
            [fM copyItemAtPath:oldPath toPath:newPath error:&error];
        }
    }
    [settingsTables[type] reloadData];                      // make sure number of rows is up to date
    long index = [fileNames[type] indexOfObject:newName];   // update the settings table in the dialog
    [settingsTables[type] selectRowIndexes:[NSIndexSet indexSetWithIndex:index] byExtendingSelection:NO];
    [settingsTables[type] scrollRowToVisible:index];
    [self validateButtons:type];
}

- (NSDictionary *)extractPluginSettings;
{
    NSString *windowFramePrefix = [NSString stringWithFormat:@"NSWindow Frame %@", self.prefix];
    NSMutableDictionary *appSettingsDict = [NSMutableDictionary dictionaryWithDictionary:
                                        [[NSUserDefaults standardUserDefaults] dictionaryRepresentation]];
    NSMutableDictionary *pluginSettingsDict = [[NSMutableDictionary alloc] init];
    for (NSString *key in appSettingsDict) {
        if ([key hasPrefix:self.prefix] || [key hasPrefix:windowFramePrefix]) {
            [pluginSettingsDict setObject:[appSettingsDict objectForKey:key] forKey:key];
        }
    }
    return pluginSettingsDict;
}

- (void)getPluginSettingsFileNames;
{
    NSString *fileName;
    NSError *error;

    [self.pluginFileNames removeAllObjects];
    NSString *filePath = [self pathSelectedForType:kPluginType name:nil];
    NSFileManager *fM = [NSFileManager defaultManager];
    NSDirectoryEnumerator *dirEnum = [fM enumeratorAtPath:filePath];
    while (fileName = [dirEnum nextObject]) {
        NSArray *pathComponents = [fileName componentsSeparatedByString:@"."];
        if (pathComponents.count < 3) {         // deprecated settings files
            continue;
        }
        NSString *extension = pathComponents[pathComponents.count - 1];
        if ([extension isEqualToString:@"settings"]) {              // only consider files with .settings extension
            NSString *settingsFileName = pathComponents[pathComponents.count - 2];
            NSString *appSettingsName = pathComponents[pathComponents.count - 3];
            // delete orphaned plugin settings files
            if ([self.appFileNames indexOfObject:appSettingsName] == NSNotFound) {
                NSString *pathToRemove = [filePath stringByAppendingFormat:@"/%@", fileName];
                [fM removeItemAtPath:pathToRemove error:&error];
                continue;
            }
            // display only plugin setting files are for the currently selected application settings file
            if (self.appSettingsTable.selectedRow >= 0 &&
                                [appSettingsName isEqualTo:self.appFileNames[self.appSettingsTable.selectedRow]]) {
                [self.pluginFileNames addObject:settingsFileName];
            }
        }
        [dirEnum skipDescendents];                // don't go into any subdirectories (shouldn't be any)
    }
    // getPluginSettingsFileNames get called only when the selected app settings file changes.  We want to select
    // the plugin settings file that is active for the newly selected app settings file, but we can only find that
    // by reading that app settings file.
    [self.pluginFileNames sortUsingSelector:@selector(caseInsensitiveCompare:)];
    [self validateButtons:kPluginType];
    [self.pluginSettingsTable reloadData];                                 // make sure number of rows is up to date
    NSString *activeAppName = self.appFileNames[self.appSettingsTable.selectedRow];
    NSString *activeAppPath = [kSettingsPath stringByAppendingFormat:@"/%@.settings", activeAppName];
    NSDictionary *activeAppDict = [NSDictionary dictionaryWithContentsOfFile:activeAppPath];
    NSString *activePluginName = [activeAppDict objectForKey:kLLActivePluginSettingsKey];
    long settingsIndex = [self.pluginFileNames indexOfObject:activePluginName];
    if (settingsIndex != NSNotFound) {
        [self.pluginSettingsTable selectRowIndexes:[NSIndexSet indexSetWithIndex:settingsIndex] byExtendingSelection:NO];
        [self.pluginSettingsTable scrollRowToVisible:settingsIndex];
    }
}

// Previously settings files were stored as .plists in ~/Library/Preferences using names like
// org.lablib.knot.Staircase.Animal 1.plist. We have switched over to saving the settings in
// /Library/Application Support/Knot/Settings, and storing the settings for all plugins as a dictionary we use to
// completely overwrite the current settings. getSettingsFileNames collect the settings file names and loads them
// into the GUI table.
- (void)getSettingsFileNames;
{
    NSString *fileName;
    NSArray *pathComponents;

    // Load plugin settings names from the new settings folder
    NSFileManager *fM = [NSFileManager defaultManager];
    [self.appFileNames removeAllObjects];
    NSString *filePath = [self pathSelectedForType:kAppType name:nil];
    NSDirectoryEnumerator *dirEnum = [fM enumeratorAtPath:filePath];
    while (fileName = [dirEnum nextObject]) {
        pathComponents = [fileName componentsSeparatedByString:@"."];
        NSString *extension = pathComponents[pathComponents.count - 1];
        if ([extension isEqualToString:@"settings"]) {              // only consider files with .settings extension
            NSString *settingsFileName = pathComponents[pathComponents.count - 2];
            [self.appFileNames addObject:settingsFileName];
        }
        [dirEnum skipDescendents];                      // don't go into any subdirectories (shouldn't be any)
    }
    [self.appFileNames sortUsingSelector:@selector(caseInsensitiveCompare:)];
    // Our later call to reloadData is going to cause tableViewSelectionDidChange to get called, which will change
    // the name of the active file stored in NSUserDefaults.  Get that name now, and later restore it
    NSString *activeName = [[NSUserDefaults standardUserDefaults] stringForKey:kLLActiveAppSettingsKey];
    long settingsIndex = [self.appFileNames indexOfObject:activeName];
    [self validateButtons:kAppType];
    [self.appSettingsTable reloadData];                                 // make sure number of rows is up to date
    if (settingsIndex != NSNotFound) {
        [self.appSettingsTable selectRowIndexes:[NSIndexSet indexSetWithIndex:settingsIndex] byExtendingSelection:NO];
        [self.appSettingsTable scrollRowToVisible:settingsIndex];
    }
    [[NSUserDefaults standardUserDefaults] setObject:activeName forKey:kLLActiveAppSettingsKey];    // restore
}

- (void)incrementRunTimes:(long)subjectNumber minRunTime:(float *)pMinTimeS totalRunTime:(float *)pTotalTimeS;
{
    NSString *minRunKey = [NSString stringWithFormat:@"%@MinRunTimeS", self.prefix];
    NSString *totalRunKey = [NSString stringWithFormat:@"%@TotalRunTimeS", self.prefix];

    *pMinTimeS += [[NSUserDefaults standardUserDefaults] floatForKey:minRunKey];
    *pTotalTimeS += [[NSUserDefaults standardUserDefaults] floatForKey:totalRunKey];
    [[NSUserDefaults standardUserDefaults] setFloat:*pMinTimeS forKey:minRunKey];
    [[NSUserDefaults standardUserDefaults] setFloat:*pTotalTimeS forKey:totalRunKey];
    [[NSUserDefaults standardUserDefaults] setFloat:[NSDate timeIntervalSinceReferenceDate]
                forKey:[NSString stringWithFormat:@"%@LastRunTime%ld", self.prefix, subjectNumber]];
}

- (id)init;
{
    if ((self = [super initWithWindowNibName:@"LLSettingsController"]) != nil) {
        [self window];              // force window to load and bind
        fileNames[kAppType] = _appFileNames = [[NSMutableArray alloc] init];
        settingsTables[kAppType] = _appSettingsTable;
        fileNames[kPluginType] = _pluginFileNames = [[NSMutableArray alloc] init];
        settingsTables[kPluginType] = _pluginSettingsTable;
        _settingsLock = [[NSLock alloc] init];
        // Monitor when the user moves from one table to another, and revalidate the buttons when that happens.
        [self addObserver:self forKeyPath:@"window.firstResponder" options:NSKeyValueObservingOptionNew context:nil];
   }
    return self;
}

// Load settings from a file. The type argument specifies whether they are the application or plugin specific
// values.
-(void)loadSettingsOfType:(SettingsType)type;
{
    long selectedRow = settingsTables[type].selectedRow;
    if (selectedRow < 0) {
        return;
    }
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSString *fileName = fileNames[type][selectedRow];
    NSString *filePath = [self pathSelectedForType:type name:fileName];
    NSDictionary *settingsDict = [NSMutableDictionary dictionaryWithContentsOfURL:
                                  [NSURL fileURLWithPath:filePath isDirectory:NO] error:nil];
    // load the default values into user defaults and notify everyone of the changes
    for (id key in settingsDict) {
        // The following block is a temporary insert to purge a problem from the settings files.  I tried converting
        // the subject number to a string, but it caused problems.  When I put it back to real, things blew up when
        // lingering settings files with string entries were read.  I tried purging those files many times, but the
        // problem kept reappearing.  This block converts any string subject numbers back to real
        if ([key containsString:@"SubjectNumber"]) {
            if ([[[settingsDict objectForKey:key] className] isEqualTo:@"NSTaggedPointerString"]) {
                float b = [settingsDict[key] floatValue];
                [defaults setObject:[NSNumber numberWithFloat:b] forKey:key];
            }
            else {
                [defaults setObject:settingsDict[key] forKey:key];
            }
        }
        else {
            [defaults setObject:settingsDict[key] forKey:key];
        }
    }
    [defaults setObject:fileName forKey:(type == kAppType) ? kLLActiveAppSettingsKey : kLLActivePluginSettingsKey];
    [defaults synchronize];
}

// Create a new plugin settings file. It will include the default settings for the current plugin.  We don't have
// the equivalent for application settings, because there will always be an application settings file that can be
// duplicated

- (IBAction)newPluginSettings:(id)sender;
{
    // If the requested name exists, add a number after it to make a unique name
    NSString *oldName = @"New Settings";
    NSString *newName = oldName;
    for (long count = 1; [self.pluginFileNames containsObject:newName]; count++) {
        newName = [NSString stringWithFormat:@"%@ %ld", oldName, count];
    }
    if (![self createNewSettingsFile:kPluginType name:newName contents:nil]) {
        return;
    }
    [self.pluginFileNames addObject:newName];                // add the new name to the list of settings names
    [self.pluginSettingsTable reloadData];                  // make sure number of rows is up to date
    long index = [self.pluginFileNames indexOfObject:newName];    // update the settings table in the dialog
    [self.pluginSettingsTable selectRowIndexes:[NSIndexSet indexSetWithIndex:index] byExtendingSelection:NO];
    [self.pluginSettingsTable scrollRowToVisible:index];
    [self validateButtons:kPluginType];
}

- (int)numberOfRowsInTableView:(NSTableView *)tableView;
{
    if (tableView == self.appSettingsTable) {
        return (int)self.appFileNames.count;
    }
    else if (tableView == self.pluginSettingsTable) {
        return (int)self.pluginFileNames.count;
    }
    return 0;
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                       context:(void *)context;
{
    if ([keyPath isEqualToString:@"window.firstResponder"]) {
        [self validateButtons:kAppType];
        [self validateButtons:kPluginType];
    }
}

// Return the path currently active for app or plugin.  This is distinct from the path to the file that is currently
// selected in the dialog window

- (NSString *)pathActiveForType:(SettingsType)type name:(NSString *)fileName;
{
    return [self pathForType:type name:fileName selected:NO];
}

// Return the path to the file that is currently selected in the dialog window.  This is distinct from
// the path currently active for app or plugin.

- (NSString *)pathSelectedForType:(SettingsType)type name:(NSString *)fileName;
{
    return [self pathForType:type name:fileName selected:YES];
}

// Return the path to the file that is currently selected in the dialog window.  This is distinct from
// the path currently active for app or plugin.

- (NSString *)pathForType:(SettingsType)type name:(NSString *)fileName selected:(BOOL)selectFlag;
{
    BOOL isDir;
    NSString *appSettingsName;
    NSError *error;

    // Ensure the necessary directories exist
    NSFileManager *fM = [NSFileManager defaultManager];
    NSString *settingsDir = [kSettingsPath stringByAppendingFormat:@"/%@", self.prefix];
    if (![fM fileExistsAtPath:settingsDir isDirectory:&isDir] || !isDir) {
        NSDictionary<NSFileAttributeKey, id> *attr =
                    [NSDictionary dictionaryWithObject:NSFileProtectionNone forKey:NSFileProtectionKey];
        [fM createDirectoryAtPath:settingsDir withIntermediateDirectories:YES attributes:attr error:&error];
        if (error != nil) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLSettingsController"
                                       informativeText:@"Failed to create settings folder. Create /Library/Application Support/Knot?"];
        }
    }
    if (fileName == nil) {
        return (type == kAppType) ? kSettingsPath : settingsDir;
    }
    else if (type == kAppType) {
        return [kSettingsPath stringByAppendingFormat:@"/%@.settings", fileName];
    }
    else {
        appSettingsName = (selectFlag) ? self.appFileNames[self.appSettingsTable.selectedRow] :
                        [[NSUserDefaults standardUserDefaults] stringForKey:kLLActiveAppSettingsKey];
        return [settingsDir stringByAppendingFormat:@"/%@.%@.settings", appSettingsName, fileName];
    }
}

- (void)readDayCounts:(NSArray<NSString *> *)countsKeys countsValues:(NSArray<NSValue *> *)countsValues;
{
    [self readDayCounts:countsKeys countsValues:countsValues forApp:NO];
}

// Read day counts for a summary window.  countsKeys is an ordered list of keys to use. These keys will be
// prepended with the name of the current settings file before being used.  countsValues is a correspondingly
// ordered list of long pointers, which will be updated if the stored values are not more than 12 h old.
// Note that we don't post a new writing time if we clear things here.  This is because
// some task plugins customize the contents of countsKeys and countsValues, and then call readDayCounts.  If
// we post a new writing time during the default call to readDayCounts when the LLSummaryController is initialized,
// stale customized values will look like they are fresh.  Instead, write times are always posted in
// writeDayCounts.
- (void)readDayCounts:(NSArray<NSString *> *)countsKeys countsValues:(NSArray<NSValue *> *)countsValues
                            forApp:(BOOL)forApp;
{
    // It is important that we do not do any settings reads or writes until we get the settings lock. It is
    // very easy to have critical information pulled from under us.
    [self.settingsLock lock];
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSString *dateSubjectKey = [self dateSubjectIDKey:kSummaryCountsDateKey forApp:forApp];
    double lastWriteTime = [defaults floatForKey:dateSubjectKey];
    BOOL valid = ([NSDate timeIntervalSinceReferenceDate] - lastWriteTime < 12 * 60 * 60);  // Less than 12 h old?
    long index = 0;
    for (NSString *key in countsKeys) {
        NSValue *theValue = countsValues[index++];
        long *thePtr = [theValue pointerValue];
        *thePtr = (valid) ? (long)[defaults integerForKey:[self subjectIDKey:key]] : 0;
    }
    [self.settingsLock unlock];
}

// Before switching to a new settings file, update the current settings file
- (void)saveSettings;
{
   // save app settings
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSString *fileName = [defaults stringForKey:kLLActiveAppSettingsKey];
    if (fileName == nil) {
        [self createNewSettingsFile:kAppType name:@"Settings" contents:nil];
        return;
    }
    NSDictionary *appSettingsDict = [NSMutableDictionary dictionaryWithDictionary:[defaults dictionaryRepresentation]];
    NSString *appSettingsFile = [self pathActiveForType:kAppType name:fileName];
    [appSettingsDict writeToURL:[NSURL fileURLWithPath:appSettingsFile isDirectory:NO] error:nil];

    // save plugin settings
    NSString *settingsName = [defaults stringForKey:kLLActivePluginSettingsKey];
    if (settingsName != nil) {
        NSDictionary *theSettingsDict = [self extractPluginSettings];
        NSString *pluginSettingsFile = [self pathActiveForType:kPluginType name:settingsName];
        [theSettingsDict writeToURL:[NSURL fileURLWithPath:pluginSettingsFile isDirectory:NO] error:nil];
    }
    [defaults synchronize];

}

// We only want to stop the current selection, so we put allowNextSelectionChange back to YES.
- (BOOL)selectionShouldChangeInTableView:(NSTableView *)aTableView;
{
    BOOL allow = self.allowNextSelectionChange;
    self.allowNextSelectionChange = YES;
    return allow;
}

// The selectSettings method is the only path to selecting and loading new settings to overwrite existing settings
- (void)selectSettings;
{
    if (self.matlabLaunching) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLSettingsController"
                                    informativeText:@"Cannot change settings file until Matlab finishing launching"];
         return;
    }
    // Load the array of names with all candidate files
    NSLog(@"LSettingsController:selectSettings about to call saveSettings");
    [self saveSettings];                         // saveSettings guarantees there will be at least one file
    [self getSettingsFileNames];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self.window makeFirstResponder:self.appSettingsTable];
    [NSApp runModalForWindow:self.window];
    [self.window orderOut:self];
}

- (NSString *)subjectIDKey:(NSString *)settingsKey;
{
    long subjectNumber = [[NSUserDefaults standardUserDefaults] integerForKey:kLLSubjectNumberKey];
    return [NSString stringWithFormat:@"%@%ld", settingsKey, subjectNumber];
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{
    if (tableView == self.appSettingsTable) {
        return (row < self.appFileNames.count) ? self.appFileNames[row] : @"";
    }
    else if (tableView == self.pluginSettingsTable) {
        return (row < self.pluginFileNames.count) ? self.pluginFileNames[row] : @"";
    }
    return nil;
}

- (void)tableViewSelectionDidChange:(NSNotification *)notification;
{
    if (notification.object == self.appSettingsTable) {
        [[NSUserDefaults standardUserDefaults] setObject:self.appFileNames[self.appSettingsTable.selectedRow]
                                                  forKey:kLLActiveAppSettingsKey];
        [self getPluginSettingsFileNames];              // if app settings changed, load the correct plugin settings
        self.pluginBox.title = [NSString stringWithFormat:@"%@ Specific Settings for %@",
                                [self.plugin objectForInfoDictionaryKey:@"CFBundleExecutable"],
                                self.appFileNames[self.appSettingsTable.selectedRow]];
    }
}

// tableView is called when the user tries to rename one of the settings

- (void)tableView:(NSTableView *)tableView setObjectValue:(id)object forTableColumn:(NSTableColumn *)column
              row:(int)rowIndex;
{
    NSError *error;
    
    if (tableView != self.appSettingsTable && tableView != self.pluginSettingsTable) {
        return;
    }
    NSString *newName = object;
    SettingsType type = (tableView == self.appSettingsTable) ? kAppType : kPluginType;
    NSString *oldName = fileNames[type][rowIndex];
    if ([oldName isEqual:newName]) {                                        // no change, do nothing
        return;
    }
    if (newName.length == 0) {                                              // blank name, not allowed
        [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:@"Blank name not allowed."];
        self.allowNextSelectionChange = NO;
        return;
    }
    if ([fileNames[type] containsObject:newName]) {                          // name taken
        [LLSystemUtil runAlertPanelWithMessageText:self.className
               informativeText:[NSString stringWithFormat:@"The name \"%@\" is already in use, please select another.",
               newName]];
        self.allowNextSelectionChange = NO;
        return;
    }
    
    // we will accept the change
    NSFileManager *fM = [NSFileManager defaultManager];
    // If we are changing the name of application settings, we need to change the name of any associated plugin
    // settings as well.  We need to do this before changing the app name, because it affects the path.
    if (tableView == self.appSettingsTable) {
        for (NSString *pName in self.pluginFileNames) {
            NSString *pluginPath = [self pathSelectedForType:kPluginType name:nil];
            NSString *oldPath = [pluginPath stringByAppendingFormat:@"/%@.%@.settings", oldName, pName];
            NSString *newPath = [pluginPath stringByAppendingFormat:@"/%@.%@.settings", object, pName];
            [fM moveItemAtPath:oldPath toPath:newPath error:&error];
        }
    }
    [fM moveItemAtPath:[self pathSelectedForType:type name:oldName] toPath:[self pathSelectedForType:type name:newName]
                                                                                        error:&error];
    fileNames[type][rowIndex] = object;
    // If we've renamed the active file, change the listing for the active file
    if (tableView == self.appSettingsTable) {
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        NSString *activeFile = [defaults stringForKey:kLLActiveAppSettingsKey];
        if ([oldName isEqualToString:activeFile]) {
            [defaults setObject:newName forKey:kLLActiveAppSettingsKey];
        }
   }
}

- (NSDictionary *)userDefaultsDict;
{
    NSString *pluginValuesPath;
    NSDictionary *pluginValuesDict;

    if ((pluginValuesPath = [self.plugin pathForResource:@"UserDefaults" ofType:@"plist"]) == nil) {
        return nil;
    }
    if ((pluginValuesDict = [NSDictionary dictionaryWithContentsOfFile:pluginValuesPath]) == nil) {
        return nil;
    }
    return pluginValuesDict;
}

- (void)validateButtons:(SettingsType)type;
{
    BOOL duplicateEnable = settingsTables[type] == self.window.firstResponder && fileNames[type].count > 0;
    if (type == kAppType) {
        self.appDuplicateButton.enabled = duplicateEnable;
        self.appDeleteButton.enabled = fileNames[type].count > 1 && settingsTables[type].selectedRow >= 0 &&
                                                            self.appSettingsTable == self.window.firstResponder;
    }
    if (type == kPluginType) {
        self.pluginDuplicateButton.enabled = duplicateEnable;
        self.pluginDeleteButton.enabled = fileNames[type].count > 0 && settingsTables[type].selectedRow >= 0 &&
                                                        self.pluginSettingsTable == self.window.firstResponder;
        self.pluginNewButton.enabled = self.pluginSettingsTable == self.window.firstResponder &&
                                                                                        fileNames[type].count <= 0;
    }
}

- (void)writeDayCounts:(NSArray<NSString *> *)countsKeys countsValues:(NSArray<NSValue *> *)countsValues;
{
    [self writeDayCounts:countsKeys countsValues:countsValues forApp:NO];
}

// Write day counts for a summary window.  countsKeys is an ordered list of keys to use.  These keys will be
// prepended with the current subject number before being used.  countsValues is a correspondingly
// ordered list of long pointers, which will written using the corresponding (modified) keys.
- (void)writeDayCounts:(NSArray<NSString *> *)countsKeys countsValues:(NSArray<NSValue *> *)countsValues forApp:(BOOL)forApp;
{
    [self.settingsLock lock];
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    long index = 0;
    for (id key in countsKeys) {
        NSValue *theValue = countsValues[index++];
        long *thePtr = [theValue pointerValue];
        [defaults setObject:[NSNumber numberWithLong:*thePtr] forKey:[self subjectIDKey:key]];
    }
    [defaults setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:
                                        [self dateSubjectIDKey:kSummaryCountsDateKey forApp:forApp]];
    [self.settingsLock unlock];
}

@end
 
