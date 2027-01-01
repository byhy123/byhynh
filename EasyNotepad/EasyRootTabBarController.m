//
//  EasyRootTabBarController.m
//  EasyNotepad
//

#import "EasyRootTabBarController.h"
#import "LogViewController.h"
#import "EasySettingsViewController.h"

@implementation EasyRootTabBarController

- (void)viewDidLoad {
    [super viewDidLoad];

    LogViewController *logVC = [[LogViewController alloc] init];
    logVC.title = @"日志";
    UINavigationController *logNav = [[UINavigationController alloc] initWithRootViewController:logVC];
    logNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"日志"
                                                      image:[UIImage systemImageNamed:@"terminal"]
                                              selectedImage:nil];

    EasySettingsViewController *settingsVC = [[EasySettingsViewController alloc] init];
    settingsVC.title = @"设置";
    UINavigationController *settingsNav = [[UINavigationController alloc] initWithRootViewController:settingsVC];
    settingsNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"设置"
                                                           image:[UIImage systemImageNamed:@"gearshape"]
                                                   selectedImage:nil];

    self.viewControllers = @[logNav, settingsNav];
    self.selectedIndex = 1;
    self.tabBar.tintColor = [UIColor systemBlueColor];
}

@end
