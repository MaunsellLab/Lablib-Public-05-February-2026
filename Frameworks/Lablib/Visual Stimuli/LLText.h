
#import <AppKit/AppKit.h>
#import <Lablib/LLVisualStimulus.h>
#import <MetalKit/MetalKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface LLText : LLVisualStimulus

@property (nonatomic, assign) long fontSizePt;
@property (nonatomic, retain) NSString *text;

- (instancetype) init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
