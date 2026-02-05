//
//  IDRCohViolations.h
//  IDReadout
//
//  Created by John Maunsell on 11/5/25.
//

#ifndef IDRCohViolations_h
#define IDRCohViolations_h

@interface IDRCohViolations :NSObject <NSTableViewDataSource, NSTableViewDelegate>
{
}

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithTable:(NSTableView *)table blockStatusPtr:(BlockStatus *)pBS type:(ChangeType)type;
- (void)updateBlockStatus;

@end

#endif /* IDRCohViolations_h */
