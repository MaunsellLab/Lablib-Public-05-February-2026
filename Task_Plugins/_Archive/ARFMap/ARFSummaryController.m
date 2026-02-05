//
// ARFSummaryController.m
// Knot
//
// Window with summary information trial events.
//
// Copyright 2003-2025. All rights reserved.
//

#define NoGlobals

#import "ARFSummaryController.h"
#import "ARF.h"

#define kEOTDisplayTimeS        1.0
#define kLastEOTTypeDisplayed   kEOTIgnored        // Count everything up to kEOTIgnored
#define kPlotBinsDefault        10
#define kTableRows                (kLastEOTTypeDisplayed + 6) // extra for blank rows, total, etc.
#define    kXTickSpacing            100

typedef NS_ENUM(unsigned int, ARFRowType) {kBlankRow0 = kLastEOTTypeDisplayed + 1, kComputerRow, kBlankRow1, kRewardsRow, kTotalRow};
typedef NS_ENUM(unsigned int, ARFColumnType) {kColorColumn = 0, kEOTColumn, kDayColumn, kRecentColumn};

NSString *ARFSummaryAutosaveKey = @"ARFSummaryAutosave";
NSString *ARFSummaryWindowBrokeKey = @"ARFSummaryWindowBroke";
NSString *ARFSummaryWindowComputerKey = @"ARFSummaryWindowComputer";
NSString *ARFSummaryWindowCorrectKey = @"ARFSummaryWindowCorrect";
NSString *ARFSummaryWindowDateKey = @"ARFSummaryWindowDate";
NSString *ARFSummaryWindowFailedKey = @"ARFSummaryWindowFailed";
NSString *ARFSummaryWindowIgnoredKey = @"ARFSummaryWindowIgnored";
NSString *ARFSummaryWindowTotalKey = @"ARFSummaryWindowTotal";
NSString *ARFSummaryWindowWrongKey = @"ARFSummaryWindowWrong";
NSString *ARFSummaryWindowVisibleKey = @"ARFSummaryWindowVisible";
NSString *ARFSummaryWindowZoomKey = @"ARFSummaryWindowZoom";

@implementation ARFSummaryController
{
    NSSize                baseMaxContentSize;
    long                 eotCode;
    NSDictionary        *fontAttr;
    NSDictionary        *labelFontAttr;
    NSDictionary        *leftFontAttr;
    long                 lastEOTCode;
    BOOL                newTrial;
    long                recentComputer;            // Count of trials with computer certification errors
    long                recentEOTs[kEOTTypes];
    long                recentEOTTotal;
    
    IBOutlet            LLEOTView *recentPlot;
    IBOutlet            LLEOTHistoryView *eotHistory;
    IBOutlet            NSTableView *percentTable;
    IBOutlet            NSScrollView *scrollView;
    IBOutlet            NSPopUpButton *zoomButton;
}

- (IBAction)changeZoom:(id)sender {

    long zoomValue;
    
    zoomValue = [[sender selectedCell] tag];
    [self setScaleFactor:zoomValue / 100.0];
    [[NSUserDefaults standardUserDefaults] setObject:@((int)zoomValue)
                forKey:ARFSummaryWindowZoomKey];
}

//- (void)dealloc {
//
//    [[NSUserDefaults standardUserDefaults] setFloat:[NSDate timeIntervalSinceReferenceDate] forKey:ARFSummaryWindowDateKey];
//    [[NSUserDefaults standardUserDefaults] setInteger:recentEOTs[kEOTBroke] forKey:ARFSummaryWindowBrokeKey];
//    [[NSUserDefaults standardUserDefaults] setInteger:recentEOTs[kEOTCorrect] forKey:ARFSummaryWindowCorrectKey];
//    [[NSUserDefaults standardUserDefaults] setInteger:recentEOTs[kEOTFailed] forKey:ARFSummaryWindowFailedKey];
//    [[NSUserDefaults standardUserDefaults] setInteger:recentEOTs[kEOTIgnored] forKey:ARFSummaryWindowIgnoredKey];
//    [[NSUserDefaults standardUserDefaults] setInteger:recentEOTs[kEOTWrong] forKey:ARFSummaryWindowWrongKey];
//    [[NSUserDefaults standardUserDefaults] setInteger:recentEOTTotal forKey:ARFSummaryWindowTotalKey];
//    [[NSUserDefaults standardUserDefaults] setInteger:recentComputer forKey:ARFSummaryWindowComputerKey];
//}
    
//    - (instancetype)init {
//
//        NSRect maxScrollRect;
//        double timeNow, timeStored;
//        NSScroller *hScroller, *vScroller;
//        
//        if ((self = [super initWithWindowNibName:@"ARFSummaryController"]) != Nil) {
//            self.windowFrameAutosaveName = ARFSummaryAutosaveKey;
//            [self setShouldCascadeWindows:NO];
//            [self window];                            // Force the window to load now
//
//            fontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
//                    alignment:NSTextAlignmentRight tailIndex:-12];
//            labelFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
//                    alignment:NSTextAlignmentRight tailIndex:0];
//            leftFontAttr = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
//                    alignment:NSTextAlignmentLeft tailIndex:0];
//            
//            recentPlot.eotData = recentEOTs;
//        
//            // Work down from the default window max size to a default content max size, which 
//            // we will use as a reference for setting window max size when the view scaling is changed.
//        
//            maxScrollRect = [NSWindow contentRectForFrameRect:
//                NSMakeRect(0, 0, self.window.maxSize.width, self.window.maxSize.height)
//                styleMask:self.window.styleMask];
//    #if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
//            hScroller = scrollView.horizontalScroller;
//            vScroller = scrollView.verticalScroller;
//            baseMaxContentSize = [NSScrollView contentSizeForFrameSize:maxScrollRect.size
//                    horizontalScrollerClass:[hScroller class] verticalScrollerClass:[vScroller class]
//                    borderType:scrollView.borderType
//                    controlSize:hScroller.controlSize scrollerStyle:hScroller.scrollerStyle];
//    #else
//            baseMaxContentSize = [NSScrollView contentSizeForFrameSize:maxScrollRect.size
//                                                 hasHorizontalScroller:YES hasVerticalScroller:YES
//                                                            borderType:[scrollView borderType]];
//    #endif
//            lastEOTCode = -1;
//        
//            
//            timeStored = [[NSUserDefaults standardUserDefaults] floatForKey:ARFSummaryWindowDateKey];
//            timeNow = [NSDate timeIntervalSinceReferenceDate];
//            if (timeNow - timeStored < 12 * 60 * 60) {            // Less than 12 h old?
//                recentEOTs[kEOTBroke] = [[NSUserDefaults standardUserDefaults] integerForKey:ARFSummaryWindowBrokeKey];
//                recentEOTs[kEOTCorrect] = [[NSUserDefaults standardUserDefaults] integerForKey:ARFSummaryWindowCorrectKey];
//                recentEOTs[kEOTFailed] = [[NSUserDefaults standardUserDefaults] integerForKey:ARFSummaryWindowFailedKey];
//                recentEOTs[kEOTIgnored] = [[NSUserDefaults standardUserDefaults] integerForKey:ARFSummaryWindowIgnoredKey];
//                recentEOTs[kEOTWrong] = [[NSUserDefaults standardUserDefaults] integerForKey:ARFSummaryWindowWrongKey];
//                recentEOTTotal = [[NSUserDefaults standardUserDefaults] integerForKey:ARFSummaryWindowTotalKey];
//                recentComputer = [[NSUserDefaults standardUserDefaults] integerForKey:ARFSummaryWindowComputerKey];
//            }
//        }
//        return self;
//    }

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent {

    NSMutableParagraphStyle *para; 
    NSMutableDictionary *attr;
    
        para = [[NSMutableParagraphStyle alloc] init];
        [para setParagraphStyle:[NSParagraphStyle defaultParagraphStyle]];
        para.alignment = align;
        para.tailIndent = indent;
        
        attr = [[NSMutableDictionary alloc] init];
        attr[NSFontAttributeName] = font;
        attr[NSParagraphStyleAttributeName] = para;
        return attr;
}

- (int)numberOfRowsInTableView:(NSTableView *)tableView {
    return kTableRows;
}

// Return an NSAttributedString for a cell in the percent performance table

- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row {

    long column;
    NSString *string;
    NSDictionary *attr = fontAttr;
 
    if (row == kBlankRow0 || row == kBlankRow1) {        // the blank rows
        return @" ";
    }
    column = tableColumn.identifier.intValue;
    switch (column) {
        case kColorColumn:
            string = @" ";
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
                string = [NSString stringWithFormat:@"%ld", recentEOTTotal];
            }
            else if (row == kRewardsRow) {
                string = [NSString stringWithFormat:@"%ld", recentEOTs[kEOTCorrect]];
            }
            else if (recentEOTTotal == 0) {
                string = @" ";
            }
            else if (row == kComputerRow) {        // row reserved for computer failures
               string = [NSString stringWithFormat:@"%ld", recentComputer];
            }
            else {
               string = [NSString stringWithFormat:@"%ld%%", 
                            (long)round(recentEOTs[kLastEOTTypeDisplayed - row] * 100.0 / recentEOTTotal)];
            }
            break;
        default:
            string = @"???";
            break;
    }
    return [[NSAttributedString alloc] initWithString:string attributes:attr];
}

- (void) positionZoomButton {

    NSRect scrollerRect, buttonRect;
   
    scrollerRect = scrollView.horizontalScroller.frame;
    scrollerRect.size.width = scrollView.frame.size.width - scrollerRect.size.height - 8;
    NSDivideRect(scrollerRect, &buttonRect, &scrollerRect, 60.0, NSMaxXEdge);
    scrollView.horizontalScroller.frame = scrollerRect;
    [scrollView.horizontalScroller setNeedsDisplay:YES];
    buttonRect.origin.y += buttonRect.size.height;                // Offset because the clipRect is flipped
    buttonRect.origin = [self.window.contentView convertPoint:buttonRect.origin fromView:scrollView];
    zoomButton.frame = NSInsetRect(buttonRect, 1.0, 1.0);
    [zoomButton setNeedsDisplay:YES];
}

- (void) setScaleFactor:(double)factor {

    NSSize maxContentSize;
    NSRect scrollFrameRect, windowFrameRect;
    NSScroller *hScroller, *vScroller;
    double delta;
    static double scaleFactor = 1.0;
  
    if (scaleFactor != factor) {
        delta = factor / scaleFactor;
        [scrollView.contentView scaleUnitSquareToSize:NSMakeSize(delta, delta)];
        scaleFactor = factor;
        [self positionZoomButton];
        [scrollView display];

// Limit the maximum size of the window.  
  
        maxContentSize.width = baseMaxContentSize.width * factor;
        maxContentSize.height = baseMaxContentSize.height * factor;
        scrollFrameRect.origin = NSMakePoint(0, 0);
        hScroller = scrollView.horizontalScroller;
        vScroller = scrollView.verticalScroller;
        scrollFrameRect.size = [NSScrollView frameSizeForContentSize:maxContentSize
                horizontalScrollerClass:[hScroller class] verticalScrollerClass:[vScroller class]
                borderType:scrollView.borderType
                controlSize:hScroller.controlSize scrollerStyle:hScroller.scrollerStyle];
        windowFrameRect = [NSWindow frameRectForContentRect:scrollFrameRect
                styleMask:self.window.styleMask];
        self.window.maxSize = windowFrameRect.size;
   }
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row {

    if (tableView == percentTable) {
        return [self percentTableColumn:tableColumn row:row];
    }
    else {
        return @"";
    }
}

- (BOOL)tableView:(NSTableView *)tableView shouldSelectRow:(int)row {

    return NO;
}

// Display the color patches showing the EOT color coding, and highlight the text for the last EOT type

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn                     row:(int)rowIndex {

    long column;
    
    if (tableView == percentTable) { 
        column = tableColumn.identifier.intValue;
        if (column == kColorColumn) {
            [cell setDrawsBackground:YES]; 
            if (rowIndex <= kLastEOTTypeDisplayed) {
                [cell setBackgroundColor:[LLStandardDataEvents eotColor:kLastEOTTypeDisplayed - rowIndex]];
            }
            else {
                [cell setBackgroundColor:[NSColor whiteColor]];
            }
        }
        else {
            if (!newTrial && (lastEOTCode >= 0) && (lastEOTCode == (kLastEOTTypeDisplayed - rowIndex))) {
                [cell setBackgroundColor:[NSColor cyanColor]];
            }
            else {
                [cell setBackgroundColor:[NSColor whiteColor]];
            }
        }
    }
}

- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
{
    return nil;
}

- (void)windowDidBecomeKey:(NSNotification *)aNotification {

    [[NSUserDefaults standardUserDefaults] setObject:@YES
                forKey:ARFSummaryWindowVisibleKey];
}

- (void) windowDidLoad;
{
    long index, defaultZoom;

    [zoomButton.cell setBordered:NO];
    [zoomButton.cell setBezeled:YES];
    zoomButton.cell.font = [NSFont labelFontOfSize:10.0];
    defaultZoom = [[NSUserDefaults standardUserDefaults] integerForKey:ARFSummaryWindowZoomKey];
    for (index = 0; index < zoomButton.itemArray.count; index++) {
        if ([zoomButton itemAtIndex:index].tag == defaultZoom) {
            [zoomButton selectItemAtIndex:index];
            [self setScaleFactor:defaultZoom / 100.0];
            break;
        }
    }
    [self.window setFrameUsingName:ARFSummaryAutosaveKey];            // Needed when opened a second time
    if ([[NSUserDefaults standardUserDefaults] boolForKey:ARFSummaryWindowVisibleKey]) {
        [self.window makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    }
    
    [self positionZoomButton];                            // position zoom must be after visible
    [percentTable reloadData];
    [super windowDidLoad];
}

// We use a delegate method to detect when the window has resized, and 
// adjust the postion of the zoom button when it does.

- (void)windowDidResize:(NSNotification *)aNotification {

    [self positionZoomButton];
}

- (BOOL)windowShouldClose:(NSNotification *)aNotification {

    [self.window orderOut:self];
    [[NSUserDefaults standardUserDefaults] setObject:@NO forKey:ARFSummaryWindowVisibleKey];
    [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    return NO;
}

//
// Methods related to data events follow:
//

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long index;
    
    recentComputer = recentEOTTotal = 0;
    for (index = 0; index <= kLastEOTTypeDisplayed; index++) {
        recentEOTs[index] = 0;
    }
    [eotHistory reset];
    dispatch_async(dispatch_get_main_queue(), ^{
        [self->eotHistory setNeedsDisplay:YES];
        [self->percentTable reloadData];
        [self->recentPlot setNeedsDisplay:YES];
    });
}

- (void)trialCertify:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long certifyCode; 
    
    [eventData getBytes:&certifyCode length:sizeof(long)];
    if (certifyCode != 0) { // -1 because computer errors stored separately
        recentComputer++;  
    }
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&eotCode length:sizeof(long)];
    if (eotCode <= kLastEOTTypeDisplayed) {
        recentEOTs[eotCode]++;
        recentEOTTotal++;  
    }
    newTrial = NO;
    lastEOTCode = eotCode;
    [eotHistory addEOT:eotCode];
    [self->percentTable reloadData];
    [self->recentPlot setNeedsDisplay:YES];
    [self writeDayCounts];
}

@end
