#import <UIKit/UIKit.h>
#import <Preferences/PSViewController.h>

@interface BPCheckController : PSViewController
@property(nonatomic,strong) UITextField *appID;
@property(nonatomic,strong) UISegmentedControl *region;
@property(nonatomic,strong) UITextView *report;
@property(nonatomic,strong) NSURLSessionDataTask *request;
@end

@implementation BPCheckController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"应用兼容检查";
    self.view.backgroundColor = UIColor.systemGroupedBackgroundColor;
    _appID = [UITextField new];
    _appID.borderStyle = UITextBorderStyleRoundedRect;
    _appID.placeholder = @"App Store 数字 ID";
    _appID.text = @"6760173601";
    _appID.keyboardType = UIKeyboardTypeNumberPad;
    _region = [[UISegmentedControl alloc] initWithItems:@[@"美区", @"中国大陆", @"港区", @"日区"]];
    _region.selectedSegmentIndex = 0;
    UIButton *check = [UIButton buttonWithType:UIButtonTypeSystem];
    [check setTitle:@"查询 Apple 商店要求" forState:UIControlStateNormal];
    [check addTarget:self action:@selector(lookup) forControlEvents:UIControlEventTouchUpInside];
    _report = [UITextView new];
    _report.editable = NO;
    _report.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    _report.backgroundColor = UIColor.clearColor;
    _report.text = @"已预填 Muse from Meta。点击查询才会向 Apple 提交应用 ID 和商店地区。\n\n只检查当前商店版本，不修改系统，不判断应用能否实际启动。";
    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[_appID,_region,check,_report]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 15;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];
    UILayoutGuide *g = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[[stack.topAnchor constraintEqualToAnchor:g.topAnchor constant:18], [stack.leadingAnchor constraintEqualToAnchor:g.leadingAnchor constant:18], [stack.trailingAnchor constraintEqualToAnchor:g.trailingAnchor constant:-18], [stack.bottomAnchor constraintEqualToAnchor:g.bottomAnchor]]];
}
- (void)lookup {
    [self.view endEditing:YES];
    [self.request cancel]; self.request = nil;
    NSString *number = self.appID.text;
    if (![[NSPredicate predicateWithFormat:@"SELF MATCHES %@", @"[0-9]{1,15}"] evaluateWithObject:number]) {
        self.report.text = @"请输入数字 ID，而非完整链接。"; return;
    }
    NSString *store = @[@"us",@"cn",@"hk",@"jp"][self.region.selectedSegmentIndex];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"https://itunes.apple.com/lookup?id=%@&country=%@",number,store]];
    self.report.text = @"查询中…";
    __weak BPCheckController *weakSelf = self;
    __block __weak NSURLSessionDataTask *pending;
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        id json = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
        id rows = [json isKindOfClass:NSDictionary.class] ? json[@"results"] : nil;
        dispatch_async(dispatch_get_main_queue(), ^{
            BPCheckController *vc = weakSelf;
            if (!vc || !pending || pending != vc.request) return;
            if (error || ![rows isKindOfClass:NSArray.class]) {vc.report.text = @"查询失败，请检查网络或稍后重试。"; return;}
            NSDictionary *app = [rows firstObject];
            if (![app isKindOfClass:NSDictionary.class]) {vc.report.text = @"该区未找到此应用，请检查 ID 或地区。"; return;}
            NSString *minimum = app[@"minimumOsVersion"];
            if (![minimum isKindOfClass:NSString.class] || ![[NSPredicate predicateWithFormat:@"SELF MATCHES %@", @"[0-9]+([.][0-9]+){0,2}"] evaluateWithObject:minimum]) {vc.report.text = @"未返回可识别的最低系统版本。"; return;}
            NSArray *v = [minimum componentsSeparatedByString:@"."];
            NSOperatingSystemVersion need = {[v[0] integerValue], v.count>1?[v[1] integerValue]:0, v.count>2?[v[2] integerValue]:0};
            BOOL ok = [NSProcessInfo.processInfo isOperatingSystemAtLeastVersion:need];
            vc.report.text = [NSString stringWithFormat:@"%@ · %@\n\n本机 iOS %@\n商店最低 iOS %@\n\n%@\n\n仅比较系统版本，不检测硬件、历史版本或运行时依赖。", app[@"trackName"],app[@"version"],UIDevice.currentDevice.systemVersion,minimum, ok?@"满足最低系统要求。":@"当前版本要求更高的系统。"];
        });
    }];
    self.request = task; pending = task; [task resume];
}
@end
