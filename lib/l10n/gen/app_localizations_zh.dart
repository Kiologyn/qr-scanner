// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '二维码扫描器';

  @override
  String get cameraNoPermission => '无法访问相机。\n请在应用设置中允许访问，或从相册打开照片。';

  @override
  String get cameraUnavailable => '相机不可用。';

  @override
  String get retry => '重试';

  @override
  String get history => '历史记录';

  @override
  String get openPhoto => '打开照片';

  @override
  String get flashlight => '手电筒';

  @override
  String get galleryLoadError => '无法打开图片';

  @override
  String get galleryNoCode => '图片中未找到二维码';

  @override
  String galleryPickCode(int count) {
    return '找到 $count 个二维码，请点按需要的那个';
  }

  @override
  String get historyClearTitle => '清空历史记录？';

  @override
  String get historyClearBody => '所有扫描过的二维码都将被删除。';

  @override
  String get cancel => '取消';

  @override
  String get clear => '清空';

  @override
  String get historyEntryDeleted => '记录已删除';

  @override
  String get undo => '撤销';

  @override
  String get historyClearTooltip => '清空历史记录';

  @override
  String get historyEmpty => '暂无历史记录';

  @override
  String get historyEmptyHint => '扫描过的二维码会显示在这里';

  @override
  String todayAt(String time) {
    return '今天 $time';
  }

  @override
  String yesterdayAt(String time) {
    return '昨天 $time';
  }

  @override
  String get sourceText => '原始文本';

  @override
  String get copy => '复制';

  @override
  String get copied => '已复制';

  @override
  String get share => '分享';

  @override
  String get open => '打开';

  @override
  String openIn(String app) {
    return '在 $app 中打开';
  }

  @override
  String get openInApp => '在应用中打开';

  @override
  String get connect => '连接';

  @override
  String get copyPassword => '复制密码';

  @override
  String get addContact => '添加到通讯录';

  @override
  String get call => '拨打电话';

  @override
  String get sendEmail => '发送邮件';

  @override
  String get writeSms => '写短信';

  @override
  String get sendSms => '发送短信';

  @override
  String get openMap => '在地图中打开';

  @override
  String get addToCalendar => '添加到日历';

  @override
  String get openFailedTitle => '无法打开';

  @override
  String appNotInstalled(String app) {
    return '未安装 $app。';
  }

  @override
  String get noAppForLink => '未找到可以打开此链接的应用。';

  @override
  String get close => '关闭';

  @override
  String get openInBrowser => '在浏览器中打开';

  @override
  String get install => '安装';

  @override
  String get noAppForAction => '未找到可执行此操作的应用';

  @override
  String get actionFailed => '无法完成此操作';

  @override
  String get typeUrl => '链接';

  @override
  String get typeAppLink => '应用链接';

  @override
  String get typeWifi => 'Wi-Fi 网络';

  @override
  String get typeContact => '联系人';

  @override
  String get typePhone => '电话';

  @override
  String get typeSms => '短信';

  @override
  String get typeEmail => '电子邮件';

  @override
  String get typeGeo => '位置';

  @override
  String get typeEvent => '日程';

  @override
  String get typeText => '文本';

  @override
  String get fieldUrl => '地址';

  @override
  String get fieldAddress => '地址';

  @override
  String get fieldNetwork => '网络';

  @override
  String get fieldSecurity => '安全性';

  @override
  String get securityOpen => '无密码';

  @override
  String get fieldPassword => '密码';

  @override
  String get fieldHidden => '隐藏网络';

  @override
  String get yes => '是';

  @override
  String get fieldName => '姓名';

  @override
  String get fieldOrganization => '公司';

  @override
  String get fieldJobTitle => '职位';

  @override
  String get fieldPhone => '电话';

  @override
  String get fieldEmail => '邮箱';

  @override
  String get fieldWebsite => '网站';

  @override
  String get fieldNote => '备注';

  @override
  String get fieldNumber => '号码';

  @override
  String get fieldMessage => '内容';

  @override
  String get fieldTo => '收件人';

  @override
  String get fieldSubject => '主题';

  @override
  String get fieldCoordinates => '坐标';

  @override
  String get fieldPlace => '地点';

  @override
  String get fieldTitle => '标题';

  @override
  String get fieldStart => '开始';

  @override
  String get fieldEnd => '结束';

  @override
  String get fieldDescription => '描述';

  @override
  String get appYandexMaps => 'Yandex 地图';

  @override
  String get appYandexNavi => 'Yandex 导航';

  @override
  String get appBitcoin => '比特币付款';

  @override
  String get appEthereum => '以太坊付款';

  @override
  String get appTorrent => '种子';

  @override
  String get appOtp => '双重验证密钥';

  @override
  String get appSip => 'SIP 通话';

  @override
  String get settings => '设置';

  @override
  String get settingsLockScreen => '锁屏';

  @override
  String get showOverLock => '在锁屏上打开';

  @override
  String get showOverLockHint => '无需解锁即可扫描。历史记录、照片和操作仍需解锁。';

  @override
  String get xiaomiLockPermissionHint => '在小米手机上，还需在应用设置的「其他权限」中允许「锁屏显示」。';

  @override
  String get lockShortcut => '锁屏快捷方式';

  @override
  String get lockShortcutHint => '将扫描器放在锁屏角落。切换角落时快捷方式会互换位置，选择「关闭」会恢复原来的快捷方式。';

  @override
  String get lockShortcutOff => '关闭';

  @override
  String get lockShortcutLeft => '左侧';

  @override
  String get lockShortcutRight => '右侧';

  @override
  String get lockShortcutSetup => '需要一次性设置：一项只能通过 USB 调试或无线调试授予的系统权限。';

  @override
  String get grantWithShizuku => '通过 Shizuku 授权';

  @override
  String get shizukuNotRunning => 'Shizuku 已安装但未运行。请启动它，然后回到这里。';

  @override
  String get howToSetUp => '设置方法';

  @override
  String get grantFailed => '无法授予权限。在小米手机上，请在开发者选项中开启「USB 调试（安全设置）」。';

  @override
  String get grantDenied => 'Shizuku 未允许访问';

  @override
  String get shortcutChangeFailed => '无法更改快捷方式';

  @override
  String get lockPermissionMissing => '小米尚未允许应用在锁屏上显示：请在「其他权限」中允许「锁屏显示」。';

  @override
  String get autostartMissing => '自启动已关闭，重启后快捷方式会消失。请在列表中找到 QR Scanner 并开启。';

  @override
  String get allow => '允许';

  @override
  String get turnOn => '开启';
}
