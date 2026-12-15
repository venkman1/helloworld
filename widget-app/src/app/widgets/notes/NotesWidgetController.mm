#import "NotesWidgetController.h"

@implementation NotesWidgetController

+ (NSString *)widgetID {
    return @"notes";
}

+ (NSString *)launcherTitle {
    return @"Notes App";
}

- (instancetype)init {
    self = [super initWithTitle:NotesWidgetController.launcherTitle
                   contentSize:NSMakeSize(320, 240)];
    if (!self) return nil;

    NSScrollView *scrollView = [NSTextView scrollableTextView];
    NSTextView *editor = (NSTextView *)scrollView.documentView;
    editor.richText = NO;
    editor.font = [NSFont systemFontOfSize:[NSFont systemFontSize]];

    // Pin the scroll view inside the window. The retained editor holds the note.
    NSView *content = self.window.contentView;
    scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    [content addSubview:scrollView];
    [NSLayoutConstraint activateConstraints:@[
        [scrollView.leadingAnchor constraintEqualToAnchor:content.leadingAnchor constant:12],
        [scrollView.trailingAnchor constraintEqualToAnchor:content.trailingAnchor constant:-12],
        [scrollView.topAnchor constraintEqualToAnchor:content.topAnchor constant:12],
        [scrollView.bottomAnchor constraintEqualToAnchor:content.bottomAnchor constant:-12]
    ]];

    self.window.initialFirstResponder = editor;
    return self;
}

@end
