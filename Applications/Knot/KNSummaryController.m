//
// KNSummaryController.m
// Knot
//
// Window with summary information trial events.
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLSettingsController.h>

#define NoGlobals

#import "KNSummaryController.h"

#define kLastEOTTypeDisplayed       kEOTIgnored        // Count everything up to kEOTIgnored
#define kTableRows                  (kLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.
#define kKNSummaryAutosaveKey       @"KNSummaryAutosave"
#define kKNSummaryWindowBrokeKey    @"KNSummaryWindowBroke"
#define kKNSummaryWindowComputerKey @"KNSummaryWindowComputer"
#define kKNSummaryWindowCorrectKey  @"KNSummaryWindowCorrect"
#define kKNSummaryWindowFailedKey   @"KNSummaryWindowFailed"
#define kKNSummaryWindowIgnoredKey  @"KNSummaryWindowIgnored"
#define kKNSummaryWindowTotalKey    @"KNSummaryWindowTotal"
#define kKNSummaryWindowWrongKey    @"KNSummaryWindowWrong"
#define kKNSummaryWindowVisibleKey  @"KNSummaryWindowVisible"

typedef NS_ENUM(unsigned int, KNRowType) {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
typedef NS_ENUM(unsigned int, KNColumnType) {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

@interface KNSummaryController()

@property   LLSettingsController *settingsController;

@end

@implementation KNSummaryController
{
    NSArray<NSString *> *countsKeys;
    NSArray<NSValue *>  *countsValues;
    long                dayComputer;            // Count of trials with computer certification errors
    long                dayEOTs[kEOTTypes];
    long                dayEOTTotal;
    long                eotCode;
    NSDictionary        *fontAttr;
    NSDictionary        *labelFontAttr;
    NSDictionary        *leftFontAttr;
    long                lastEOTCode;
    
    IBOutlet            LLEOTView *dayPlot;
    IBOutlet            LLEOTHistoryView *eotHistory;
    IBOutlet            NSTableView *percentTable;
}

- (void)dealloc;
{
    [[NSUserDefaults standardUserDefaults] removeObserver:self forKeyPath:kLLSubjectNumberKey];
}

-(instancetype)initWithSettingsController:(LLSettingsController *)controller;
{
    if ((self = [super initWithWindowNibName:@"KNSummaryController"]) != nil) {
        self.windowFrameAutosaveName = kKNSummaryAutosaveKey;
        [self setShouldCascadeWindows:NO];
        [self window];                            // Force the window to load now

        fontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentRight tailIndex:-12];
        labelFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentRight tailIndex:0];
        leftFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                alignment:NSTextAlignmentLeft tailIndex:0];
        dayPlot.eotData = dayEOTs;
        
        _settingsController = controller;
        countsKeys = [NSArray arrayWithObjects:
                    kKNSummaryWindowBrokeKey, kKNSummaryWindowCorrectKey, kKNSummaryWindowFailedKey,
                    kKNSummaryWindowIgnoredKey, kKNSummaryWindowWrongKey, kKNSummaryWindowTotalKey,
                    kKNSummaryWindowComputerKey, nil];
        countsValues = [NSArray arrayWithObjects:
                    [NSValue valueWithPointer:&dayEOTs[kEOTBroke]], [NSValue valueWithPointer:&dayEOTs[kEOTCorrect]],
                    [NSValue valueWithPointer:&dayEOTs[kEOTFailed]], [NSValue valueWithPointer:&dayEOTs[kEOTIgnored]],
                    [NSValue valueWithPointer:&dayEOTs[kEOTWrong]], [NSValue valueWithPointer:&dayEOTTotal],
                    [NSValue valueWithPointer:&dayComputer], nil];
        [self readDayCounts];
        [[NSUserDefaults standardUserDefaults] addObserver:self forKeyPath:kLLSubjectNumberKey
                                                   options:NSKeyValueObservingOptionNew context:NULL];
    }
    return self;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
{
        NSMutableParagraphStyle *para = [[NSMutableParagraphStyle alloc] init];
        [para setParagraphStyle:[NSParagraphStyle defaultParagraphStyle]];
        para.alignment = align;
        para.tailIndent = indent;
        NSMutableDictionary *attr = [[NSMutableDictionary alloc] init];
        attr[NSFontAttributeName] = font;
        attr[NSParagraphStyleAttributeName] = para;
        return attr;
}

- (int)numberOfRowsInTableView:(NSTableView *)tableView;
{
    return kTableRows;
}

// Return an NSAttributedString for a cell in the percent performance table
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    long column;
    NSString *string = @" ";
    NSDictionary *attr = fontAttr;
 
    if (row == kBlankRow0 || row == kBlankRow1) {        // the blank rows
        return @" ";
    }
    column = tableColumn.identifier.intValue;
    switch (column) {
        case kColorColumn:
            break;
        case kEOTColumn:
            attr = labelFontAttr;
            switch (row) {
                case kTotalRow:
                    string = @"Total:";
                    break;
                case kRewardsRow:
                    string = @"Rewards:";
                    break;
                case kComputerRow:                    // row for computer failures
                    string = @"Computer:";
                    break;
                default:
                    string = [NSString stringWithFormat:@"%@:", 
                                [LLStandardDataEvents trialEndName:kLastEOTTypeDisplayed - row]];
                    break;
            }
            break;
        case kDayColumn:
            if (row == kTotalRow) {
                string = [NSString stringWithFormat:@"%ld", dayEOTTotal];
            }
            else if (row == kRewardsRow) {
                string = [NSString stringWithFormat:@"%ld", dayEOTs[kEOTCorrect]];
            }
            else if (dayEOTTotal == 0) {
                string = @"0%";
            }
            else if (row == kComputerRow) {        // row reserved for computer failures
               string = [NSString stringWithFormat:@"%ld", dayComputer];
            }
            else {
               string = [NSString stringWithFormat:@"%ld%%", 
                            (long)round(dayEOTs[kLastEOTTypeDisplayed - row] * 100.0 / dayEOTTotal)];
            }
            break;
        default:
            string = @"???";
            break;
    }
    return [[NSAttributedString alloc] initWithString:NSLocalizedString(string, nil) attributes:attr];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                       context:(void *)context;
{
    if ([keyPath isEqualTo:kLLSubjectNumberKey]) {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            @synchronized(self) {
                [self readDayCounts];
            }
        });
    }
}

- (void)readDayCounts;
{
    [self.settingsController readDayCounts:countsKeys countsValues:countsValues forApp:YES];
    // The only time we readCounts is when we initialize or when the subject number changes. The latter
    // calls for a reset.
    [self->percentTable reloadData];
    [eotHistory reset];
    // needsDisplay must be set on main thread
    dispatch_async(dispatch_get_main_queue(), ^{
        self->dayPlot.needsDisplay = self->eotHistory.needsDisplay = YES;
    });
    lastEOTCode = -1;
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{
    if (tableView == percentTable) {
        return [self percentTableColumn:tableColumn row:row];
    }
    else {
        return @"";
    }
}

- (BOOL)tableView:(NSTableView *)tableView shouldSelectRow:(int)row;
{
    return NO;
}

// Display the color patches showing the EOT color coding, and highlight the text for the last EOT type
- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn
              row:(int)rowIndex;
{
    if (tableView != percentTable) {
        return;
    }
    [cell setDrawsBackground:YES];
    NSColor *backColor = [NSColor whiteColor];
    if (tableColumn.identifier.intValue == kColorColumn) {
        if (rowIndex <= kLastEOTTypeDisplayed) {
            backColor = [LLStandardDataEvents eotColor:kLastEOTTypeDisplayed - rowIndex];
        }
    }
    else if ((lastEOTCode >= 0) && (lastEOTCode == (kLastEOTTypeDisplayed - rowIndex))) {
            backColor = [NSColor selectedControlColor];
    }
    [cell setBackgroundColor:backColor];
}

- (void)windowDidBecomeKey:(NSNotification *)aNotification;
{
    [[NSUserDefaults standardUserDefaults] setObject:@YES forKey:kKNSummaryWindowVisibleKey];
}

- (void) windowDidLoad;
{
    self.window.delegate = self;
    self.windowFrameAutosaveName = kKNSummaryAutosaveKey;
    [self.window setFrameUsingName:kKNSummaryAutosaveKey];            // Needed when opened a second time
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kKNSummaryWindowVisibleKey]) {
        [self.window makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    }
    [self->percentTable reloadData];
}

- (BOOL)windowShouldClose:(NSNotification *)aNotification;
{
    [self.window orderOut:self];
    [[NSUserDefaults standardUserDefaults] setObject:@NO forKey:kKNSummaryWindowVisibleKey];
    [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    return NO;
}

- (void)writeDayCounts;
{
    [self.settingsController writeDayCounts:countsKeys countsValues:countsValues forApp:YES];
}

// MARK: Lablib event handlers

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime {
    long certifyCode;
    
    [eventData getBytes:&certifyCode length:sizeof(long)];
    if (certifyCode != 0) { // -1 because computer errors stored separately
        dayComputer++;  
    }
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&eotCode length:sizeof(long)];
    if (eotCode <= kLastEOTTypeDisplayed) {
        dayEOTs[eotCode]++;
        dayEOTTotal++;
        [self writeDayCounts];
    }
    lastEOTCode = eotCode;
    [eotHistory addEOT:eotCode];
    [self->percentTable reloadData];
    [self->dayPlot setNeedsDisplay:YES];
}

@end
