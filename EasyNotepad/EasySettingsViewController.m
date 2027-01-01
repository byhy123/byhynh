//
//  EasySettingsViewController.m
//  EasyNotepad
//

#import "EasySettingsViewController.h"
#import "SettingsViewController.h"
#import "DSKeepAlive.h"
#import "kexploit/kexploit_opa334.h"
#import <sys/utsname.h>

extern int controlSocket;
extern int rwSocket;

typedef NS_ENUM(NSInteger, EasySettingsSection) {
    EasySettingsSectionKeepAlive = 0,
    EasySettingsSectionPermission,
    EasySettingsSectionKernel,
    EasySettingsSectionDevice,
    EasySettingsSectionManage,
    EasySettingsSectionCount,
};

@interface EasySettingsViewController ()
@property (nonatomic, assign) BOOL busy;
@property (nonatomic, assign) BOOL krwReady;
@property (nonatomic, assign) uint64_t kernelBase;
@property (nonatomic, assign) uint64_t kernelSlide;
@end

@implementation EasySettingsViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"设置";
    self.tableView.rowHeight = 52.0;
    self.tableView.estimatedRowHeight = 52.0;
    self.tableView.backgroundColor = [UIColor systemGroupedBackgroundColor];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self refreshStatus];
}

#pragma mark - State

- (void)refreshStatus {
    BOOL ready = NO;
    if (!self.busy && controlSocket >= 0 && rwSocket >= 0 && g_kernel_base != 0) {
        ready = kexploit_krw_ready();
    }
    self.krwReady = ready;
    self.kernelBase = ready ? g_kernel_base : 0;
    self.kernelSlide = ready ? g_kernel_slide : 0;
    [self.tableView reloadData];
}

- (NSString *)deviceModel {
    struct utsname u;
    if (uname(&u) == 0 && u.machine[0]) return [NSString stringWithUTF8String:u.machine];
    return @"—";
}

- (NSString *)kernelRelease {
    struct utsname u;
    if (uname(&u) == 0 && u.release[0]) return [NSString stringWithUTF8String:u.release];
    return @"—";
}

#pragma mark - Table data

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return EasySettingsSectionCount;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    switch (section) {
        case EasySettingsSectionKeepAlive: return 1;
        case EasySettingsSectionPermission: return 2;
        case EasySettingsSectionKernel: return 3;
        case EasySettingsSectionDevice: return 3;
        case EasySettingsSectionManage: return 1;
        default: return 0;
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    switch (section) {
        case EasySettingsSectionKeepAlive: return @"进程守护";
        case EasySettingsSectionPermission: return @"权限管理";
        case EasySettingsSectionKernel: return @"内核信息";
        case EasySettingsSectionDevice: return @"设备信息";
        case EasySettingsSectionManage: return @"设备管理";
        default: return nil;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == EasySettingsSectionManage) return UITableViewAutomaticDimension;
    return 52.0;
}

- (UITableViewCell *)manageCell {
    static NSString *ident = @"ENManageCell";
    UITableViewCell *cell = [self.tableView dequeueReusableCellWithIdentifier:ident];
    if (cell) return cell;

    cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:ident];
    cell.selectionStyle = UITableViewCellSelectionStyleDefault;

    UILabel *title = [UILabel new];
    title.text = @"注销设备";
    title.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    title.textColor = [UIColor systemOrangeColor];
    title.textAlignment = NSTextAlignmentCenter;
    title.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *sub = [UILabel new];
    sub.text = @"执行注销，会自动清理 ROOT 环境，以确保系统处于干净状态。";
    sub.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightRegular];
    sub.textColor = [UIColor secondaryLabelColor];
    sub.textAlignment = NSTextAlignmentCenter;
    sub.numberOfLines = 0;
    sub.translatesAutoresizingMaskIntoConstraints = NO;

    UIView *content = cell.contentView;
    [content addSubview:title];
    [content addSubview:sub];
    [NSLayoutConstraint activateConstraints:@[
        [title.topAnchor constraintEqualToAnchor:content.topAnchor constant:14],
        [title.leadingAnchor constraintEqualToAnchor:content.leadingAnchor constant:16],
        [title.trailingAnchor constraintEqualToAnchor:content.trailingAnchor constant:-16],
        [sub.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:4],
        [sub.leadingAnchor constraintEqualToAnchor:content.leadingAnchor constant:16],
        [sub.trailingAnchor constraintEqualToAnchor:content.trailingAnchor constant:-16],
        [sub.bottomAnchor constraintEqualToAnchor:content.bottomAnchor constant:-14],
    ]];
    return cell;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == EasySettingsSectionManage) return [self manageCell];

    BOOL isPermission = (indexPath.section == EasySettingsSectionPermission);
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:(isPermission ? UITableViewCellStyleDefault : UITableViewCellStyleValue1)
                                                    reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.textLabel.font = [UIFont systemFontOfSize:17];
    cell.detailTextLabel.font = [UIFont systemFontOfSize:15];
    cell.detailTextLabel.textColor = [UIColor secondaryLabelColor];

    switch (indexPath.section) {
        case EasySettingsSectionKeepAlive: {
            cell.textLabel.text = @"进程守护";
            UISwitch *sw = [[UISwitch alloc] init];
            sw.onTintColor = [UIColor systemGreenColor];
            sw.on = [[NSUserDefaults standardUserDefaults] boolForKey:kSettingsKeepAlive];
            [sw addTarget:self
                   action:@selector(keepAliveChanged:)
         forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = sw;
            break;
        }
        case EasySettingsSectionPermission: {
            cell.textLabel.textAlignment = NSTextAlignmentCenter;
            cell.textLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
            if (indexPath.row == 0) {
                cell.textLabel.text = self.busy ? @"获取中…" : @"获取 ROOT";
                cell.textLabel.textColor = self.busy ? [UIColor systemGrayColor] : [UIColor systemBlueColor];
                cell.selectionStyle = self.busy ? UITableViewCellSelectionStyleNone
                                                : UITableViewCellSelectionStyleDefault;
            } else {
                cell.textLabel.text = @"清理 ROOT";
                cell.textLabel.textColor = self.krwReady ? [UIColor systemBlueColor]
                                                         : [UIColor systemGray3Color];
                cell.selectionStyle = (self.busy || !self.krwReady) ? UITableViewCellSelectionStyleNone
                                                                    : UITableViewCellSelectionStyleDefault;
            }
            break;
        }
        case EasySettingsSectionKernel: {
            if (indexPath.row == 0) {
                cell.textLabel.text = @"内核读写";
                cell.detailTextLabel.text = self.krwReady ? @"已就绪" : @"未就绪";
                cell.detailTextLabel.textColor = self.krwReady ? [UIColor systemGreenColor]
                                                               : [UIColor systemRedColor];
            } else if (indexPath.row == 1) {
                cell.textLabel.text = @"内核基址";
                cell.detailTextLabel.text = self.krwReady
                    ? [NSString stringWithFormat:@"0x%llx", self.kernelBase] : @"—";
            } else {
                cell.textLabel.text = @"KASLR 偏移";
                cell.detailTextLabel.text = self.krwReady
                    ? [NSString stringWithFormat:@"0x%llx", self.kernelSlide] : @"—";
            }
            break;
        }
        case EasySettingsSectionDevice: {
            if (indexPath.row == 0) {
                cell.textLabel.text = @"设备型号";
                cell.detailTextLabel.text = [self deviceModel];
            } else if (indexPath.row == 1) {
                cell.textLabel.text = @"系统版本";
                cell.detailTextLabel.text = [NSString stringWithFormat:@"iOS %@",
                                             UIDevice.currentDevice.systemVersion ?: @"?"];
            } else {
                cell.textLabel.text = @"内核版本";
                cell.detailTextLabel.text = [self kernelRelease];
            }
            break;
        }
        default:
            break;
    }
    return cell;
}

#pragma mark - Actions

- (void)keepAliveChanged:(UISwitch *)sw {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    [d setBool:sw.isOn forKey:kSettingsKeepAlive];
    [d synchronize];
    ds_keepalive_apply_enabled(sw.isOn);
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    if (indexPath.section == EasySettingsSectionPermission) {
        if (indexPath.row == 0) {
            [self acquireRoot];
        } else {
            [self cleanupRoot];
        }
    } else if (indexPath.section == EasySettingsSectionManage) {
        [self confirmLogout];
    }
}

- (void)showAlertTitle:(NSString *)title message:(NSString *)message {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:title
                                                               message:message
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"好" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)acquireRoot {
    if (self.busy) return;
    if (self.krwReady) {
        [self showAlertTitle:@"ROOT 已获取" message:@"当前会话已具备内核读写能力。"];
        return;
    }

    self.busy = YES;
    [self.tableView reloadData];

    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        int rc = kexploit_opa334();
        dispatch_async(dispatch_get_main_queue(), ^{
            self.busy = NO;
            [self refreshStatus];
            if (rc != 0) {
                [self showAlertTitle:@"获取 ROOT 失败" message:@"详情请看日志页输出。"];
            }
        });
    });
}

- (void)cleanupRoot {
    if (self.busy || !self.krwReady) return;

    self.busy = YES;
    [self.tableView reloadData];

    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        settings_destroy_springboard_remote_call_sync();
        kexploit_terminal_cleanup();
        dispatch_async(dispatch_get_main_queue(), ^{
            self.busy = NO;
            [self refreshStatus];
        });
    });
}

- (void)confirmLogout {
    if (self.busy) return;

    UIAlertController *ac = [UIAlertController
        alertControllerWithTitle:@"注销设备"
                         message:@"将清理当前 ROOT 环境并删除已保存的恢复数据。"
                  preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [ac addAction:[UIAlertAction actionWithTitle:@"注销" style:UIAlertActionStyleDestructive
                                        handler:^(UIAlertAction *a) {
        [weakSelf performLogout];
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)performLogout {
    self.busy = YES;
    [self.tableView reloadData];

    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        settings_destroy_springboard_remote_call_sync();
        kexploit_terminal_cleanup();

        NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
        [d removeObjectForKey:@"com.easynotepad.app.krw.primitive.v1"];
        [d removeObjectForKey:@"com.easynotepad.app.launchd.root-file-token.v1"];
        [d removeObjectForKey:@"com.easynotepad.app.krw.recovery.disabledBuild"];
        [d synchronize];

        dispatch_async(dispatch_get_main_queue(), ^{
            self.busy = NO;
            [self refreshStatus];
            [self showAlertTitle:@"已注销设备" message:@"ROOT 环境已清理。"];
        });
    });
}

@end
