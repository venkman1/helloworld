#import "WidgetWindowController.h"

@implementation WidgetWindowController

- (instancetype)initWithTitle:(NSString *)title
                  contentSize:(NSSize)contentSize {
    NSWindow *window = [[NSWindow alloc]
        initWithContentRect:NSMakeRect(0, 0, contentSize.width, contentSize.height)
                  styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable
                    backing:NSBackingStoreBuffered
                      defer:NO];

    // Widgets can be dragged and closed. The style mask omits minimize and resize.
    window.title = title;
    window.movable = YES;
    window.hidesOnDeactivate = NO;
    window.alphaValue = 0.9;

    // The controller keeps the window and its contents for the next opening.
    window.releasedWhenClosed = NO;

    return [super initWithWindow:window];
}

@end
