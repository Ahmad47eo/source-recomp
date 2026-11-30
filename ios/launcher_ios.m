#import <UIKit/UIKit.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <Foundation/Foundation.h>
#include <dispatch/dispatch.h>
#include "launcher_ios.h"

@interface P2LauncherController : UIViewController <UIDocumentPickerDelegate>
@property(nonatomic, assign) int argc;
@property(nonatomic, assign) char **argv;
@property(nonatomic, assign) rt_ios_game_entry entry;
@property(nonatomic, strong) UILabel *statusLabel;
@property(nonatomic, strong) UITextView *logView;
@property(nonatomic, strong) UIProgressView *progress;
@property(nonatomic, strong) UIButton *playButton;
@end

@implementation P2LauncherController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:scroll];

    UIStackView *stack = [[UIStackView alloc] init];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 16;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [scroll addSubview:stack];

    UILabel *title = [[UILabel alloc] init];
    title.text = @"Portal 2 Natif";
    title.font = [UIFont preferredFontForTextStyle:UIFontTextStyleLargeTitle];
    title.adjustsFontForContentSizeCategory = YES;

    UILabel *subtitle = [[UILabel alloc] init];
    subtitle.text = @"Native iPhone build • your own game data";
    subtitle.textColor = [UIColor secondaryLabelColor];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.text = @"Game files not imported";
    self.statusLabel.textColor = [UIColor secondaryLabelColor];
    self.statusLabel.numberOfLines = 0;

    UIButton *importButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [importButton setTitle:@"Import Portal 2 Folder" forState:UIControlStateNormal];
    importButton.titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    importButton.backgroundColor = [UIColor systemBlueColor];
    [importButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    importButton.layer.cornerRadius = 12;
    importButton.contentEdgeInsets = UIEdgeInsetsMake(14, 18, 14, 18);
    [importButton addTarget:self action:@selector(importFolder:) forControlEvents:UIControlEventTouchUpInside];

    self.progress = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    self.progress.hidden = YES;

    self.playButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.playButton setTitle:@"PLAY PORTAL 2" forState:UIControlStateNormal];
    self.playButton.titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleTitle2];
    self.playButton.backgroundColor = [UIColor systemGreenColor];
    [self.playButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.playButton.layer.cornerRadius = 14;
    self.playButton.contentEdgeInsets = UIEdgeInsetsMake(16, 18, 16, 18);
    self.playButton.enabled = [self gameIsReady];
    self.playButton.alpha = self.playButton.enabled ? 1.0 : 0.45;
    [self.playButton addTarget:self action:@selector(play:) forControlEvents:UIControlEventTouchUpInside];

    UILabel *debugTitle = [[UILabel alloc] init];
    debugTitle.text = @"Advanced Debug";
    debugTitle.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];

    self.logView = [[UITextView alloc] init];
    self.logView.editable = NO;
    self.logView.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
    self.logView.text = @"[INFO] Portal 2 Natif Launcher\n[INFO] Waiting for game data...\n";
    self.logView.backgroundColor = [UIColor secondarySystemBackgroundColor];
    self.logView.layer.cornerRadius = 10;
    [self.logView.heightAnchor constraintEqualToConstant:220].active = YES;

    [stack addArrangedSubview:title];
    [stack addArrangedSubview:subtitle];
    [stack addArrangedSubview:self.statusLabel];
    [stack addArrangedSubview:importButton];
    [stack addArrangedSubview:self.progress];
    [stack addArrangedSubview:self.playButton];
    [stack addArrangedSubview:debugTitle];
    [stack addArrangedSubview:self.logView];

    [NSLayoutConstraint activateConstraints:@[
        [stack.leadingAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.leadingAnchor constant:20],
        [stack.trailingAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.trailingAnchor constant:-20],
        [stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:24],
        [stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-24],
        [stack.widthAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.widthAnchor constant:-40]
    ]];

    [self validateAndRefresh];
}

- (BOOL)gameIsReady {
    NSString *root = [self documentsGamePath];
    NSFileManager *fm = [NSFileManager defaultManager];
    return [fm fileExistsAtPath:[root stringByAppendingPathComponent:@"portal2"]] &&
           [fm fileExistsAtPath:[root stringByAppendingPathComponent:@"platform"]] &&
           [fm fileExistsAtPath:[root stringByAppendingPathComponent:@"bin"]];
}

- (NSString *)documentsGamePath {
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    return [docs stringByAppendingPathComponent:@"game"];
}

- (void)log:(NSString *)line {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.logView.text = [self.logView.text stringByAppendingFormat:@"%@\n", line];
        [self.logView scrollRangeToVisible:NSMakeRange(self.logView.text.length, 0)];
    });
}

- (void)validateAndRefresh {
    BOOL ready = [self gameIsReady];
    self.statusLabel.text = ready ? @"✓ Portal 2 game data found" : @"Game files not imported yet";
    self.statusLabel.textColor = ready ? [UIColor systemGreenColor] : [UIColor secondaryLabelColor];
    self.playButton.enabled = ready;
    self.playButton.alpha = ready ? 1.0 : 0.45;
}

- (void)importFolder:(id)sender {
    UIDocumentPickerViewController *picker =
        [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:@[UTTypeFolder]];
    picker.delegate = self;
    picker.allowsMultipleSelection = NO;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller
 didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    NSURL *source = urls.firstObject;
    if (!source) return;

    BOOL scoped = [source startAccessingSecurityScopedResource];
    if (!scoped) {
        [self log:@"[ERROR] Could not access the selected folder."];
        return;
    }

    self.statusLabel.text = @"Importing game data…";
    self.statusLabel.textColor = [UIColor secondaryLabelColor];
    self.playButton.enabled = NO;
    self.playButton.alpha = 0.45;
    self.progress.hidden = NO;
    self.progress.progress = 0;
    [self log:[NSString stringWithFormat:@"[INFO] Import source: %@", source.path]];
    [self log:@"[INFO] Copying to Documents/game …"];

    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSString *destination = [self documentsGamePath];
        NSFileManager *fm = [NSFileManager defaultManager];
        NSError *error = nil;

        [fm createDirectoryAtPath:destination withIntermediateDirectories:YES attributes:nil error:&error];
        if (error) {
            [source stopAccessingSecurityScopedResource];
            [self finishImport:NO message:error.localizedDescription];
            return;
        }

        NSArray *items = [fm contentsOfDirectoryAtPath:source.path error:&error];
        if (error) {
            [source stopAccessingSecurityScopedResource];
            [self finishImport:NO message:error.localizedDescription];
            return;
        }

        NSArray *required = @[@"portal2", @"platform", @"bin"];
        for (NSString *name in required) {
            BOOL found = [items containsObject:name];
            if (!found) {
                [source stopAccessingSecurityScopedResource];
                [self finishImport:NO message:[NSString stringWithFormat:@"Missing required folder: %@", name]];
                return;
            }
        }

        NSUInteger total = items.count;
        NSUInteger done = 0;
        for (NSString *name in items) {
            if ([name isEqualToString:@".DS_Store"]) continue;
            NSString *src = [source.path stringByAppendingPathComponent:name];
            NSString *dst = [destination stringByAppendingPathComponent:name];

            [fm removeItemAtPath:dst error:nil];
            NSError *copyError = nil;
            [fm copyItemAtPath:src toPath:dst error:&copyError];
            if (copyError) {
                [source stopAccessingSecurityScopedResource];
                [self finishImport:NO message:[NSString stringWithFormat:@"Failed copying %@: %@", name, copyError.localizedDescription]];
                return;
            }

            done++;
            float p = total ? (float)done / (float)total : 1.0f;
            dispatch_async(dispatch_get_main_queue(), ^{
                self.progress.progress = p;
                self.statusLabel.text = [NSString stringWithFormat:@"Importing… %.0f%%", p * 100.0f];
            });
        }

        [source stopAccessingSecurityScopedResource];
        [self finishImport:YES message:@"Game data imported successfully."];
    });
}

- (void)finishImport:(BOOL)success message:(NSString *)message {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.progress.hidden = YES;
        [self log:[NSString stringWithFormat:@"[%@] %@", success ? @"OK" : @"ERROR", message]];
        [self validateAndRefresh];
        if (success) {
            self.statusLabel.text = @"✓ Portal 2 game data ready";
            self.statusLabel.textColor = [UIColor systemGreenColor];
        } else {
            self.statusLabel.text = @"Import failed";
            self.statusLabel.textColor = [UIColor systemRedColor];
        }
    });
}

- (void)play:(id)sender {
    if (![self gameIsReady]) {
        [self log:@"[ERROR] Game data is not ready."];
        return;
    }

    [self log:@"[INFO] Starting native Portal 2 engine…"];
    self.view.hidden = YES;
    self.view.window.hidden = YES;

    int argc = self.argc;
    char **argv = self.argv;
    rt_ios_game_entry entry = self.entry;
    dispatch_async(dispatch_get_main_queue(), ^{
        entry(argc, argv);
    });
}

@end

int rt_ios_launcher_start(int argc, char **argv, rt_ios_game_entry game_entry) {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *window = nil;
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]] &&
                scene.activationState != UISceneActivationStateUnattached) {
                UIWindowScene *ws = (UIWindowScene *)scene;
                window = [[UIWindow alloc] initWithWindowScene:ws];
                break;
            }
        }
        if (!window) {
            [UIApplication.sharedApplication.delegate window];
        }
        if (!window) return;

        P2LauncherController *controller = [P2LauncherController new];
        controller.argc = argc;
        controller.argv = argv;
        controller.entry = game_entry;
        window.rootViewController = controller;
        window.backgroundColor = [UIColor systemBackgroundColor];
        window.hidden = NO;
        [window makeKeyAndVisible];
    });

    // The launcher owns the process until its Play button calls the real game entry.
    // Returning here is safe because the process remains alive under UIKit/SDL.
    return 0;
}
