// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'QR-сканер';

  @override
  String get cameraNoPermission =>
      'Нет доступа к камере.\nРазрешите его в настройках приложения или откройте фото из галереи.';

  @override
  String get cameraUnavailable => 'Камера недоступна.';

  @override
  String get retry => 'Повторить';

  @override
  String get history => 'История';

  @override
  String get openPhoto => 'Открыть фото';

  @override
  String get flashlight => 'Фонарик';

  @override
  String get galleryLoadError => 'Не удалось открыть изображение';

  @override
  String get galleryNoCode => 'QR-код на изображении не найден';

  @override
  String galleryPickCode(int count) {
    return 'Найдено кодов: $count. Нажмите на нужный';
  }

  @override
  String get historyClearTitle => 'Очистить историю?';

  @override
  String get historyClearBody => 'Все отсканированные коды будут удалены.';

  @override
  String get cancel => 'Отмена';

  @override
  String get clear => 'Очистить';

  @override
  String get historyEntryDeleted => 'Запись удалена';

  @override
  String get undo => 'Отменить';

  @override
  String get historyClearTooltip => 'Очистить историю';

  @override
  String get historyEmpty => 'История пуста';

  @override
  String get historyEmptyHint => 'Здесь появятся отсканированные коды';

  @override
  String todayAt(String time) {
    return 'Сегодня, $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'Вчера, $time';
  }

  @override
  String get sourceText => 'Исходный текст';

  @override
  String get copy => 'Копировать';

  @override
  String get copied => 'Скопировано';

  @override
  String get share => 'Поделиться';

  @override
  String get open => 'Открыть';

  @override
  String openIn(String app) {
    return 'Открыть в $app';
  }

  @override
  String get openInApp => 'Открыть в приложении';

  @override
  String get connect => 'Подключиться';

  @override
  String get copyPassword => 'Копировать пароль';

  @override
  String get addContact => 'Добавить в контакты';

  @override
  String get call => 'Позвонить';

  @override
  String get sendEmail => 'Написать письмо';

  @override
  String get writeSms => 'Написать SMS';

  @override
  String get sendSms => 'Отправить SMS';

  @override
  String get openMap => 'Открыть на карте';

  @override
  String get addToCalendar => 'Добавить в календарь';

  @override
  String get openFailedTitle => 'Не удалось открыть';

  @override
  String appNotInstalled(String app) {
    return 'Приложение $app не установлено.';
  }

  @override
  String get noAppForLink =>
      'Не найдено приложение, которое открывает такие ссылки.';

  @override
  String get close => 'Закрыть';

  @override
  String get openInBrowser => 'Открыть в браузере';

  @override
  String get install => 'Установить';

  @override
  String get noAppForAction => 'Не найдено приложение для этого действия';

  @override
  String get actionFailed => 'Не удалось выполнить действие';

  @override
  String get typeUrl => 'Ссылка';

  @override
  String get typeAppLink => 'Ссылка на приложение';

  @override
  String get typeWifi => 'Сеть Wi-Fi';

  @override
  String get typeContact => 'Контакт';

  @override
  String get typePhone => 'Телефон';

  @override
  String get typeSms => 'SMS';

  @override
  String get typeEmail => 'Электронная почта';

  @override
  String get typeGeo => 'Местоположение';

  @override
  String get typeEvent => 'Событие';

  @override
  String get typeText => 'Текст';

  @override
  String get fieldUrl => 'Адрес';

  @override
  String get fieldAddress => 'Адрес';

  @override
  String get fieldNetwork => 'Сеть';

  @override
  String get fieldSecurity => 'Защита';

  @override
  String get securityOpen => 'Без пароля';

  @override
  String get fieldPassword => 'Пароль';

  @override
  String get fieldHidden => 'Скрытая сеть';

  @override
  String get yes => 'Да';

  @override
  String get fieldName => 'Имя';

  @override
  String get fieldOrganization => 'Организация';

  @override
  String get fieldJobTitle => 'Должность';

  @override
  String get fieldPhone => 'Телефон';

  @override
  String get fieldEmail => 'Почта';

  @override
  String get fieldWebsite => 'Сайт';

  @override
  String get fieldNote => 'Заметка';

  @override
  String get fieldNumber => 'Номер';

  @override
  String get fieldMessage => 'Текст';

  @override
  String get fieldTo => 'Кому';

  @override
  String get fieldSubject => 'Тема';

  @override
  String get fieldCoordinates => 'Координаты';

  @override
  String get fieldPlace => 'Место';

  @override
  String get fieldTitle => 'Название';

  @override
  String get fieldStart => 'Начало';

  @override
  String get fieldEnd => 'Конец';

  @override
  String get fieldDescription => 'Описание';

  @override
  String get appYandexMaps => 'Яндекс Карты';

  @override
  String get appYandexNavi => 'Яндекс Навигатор';

  @override
  String get appBitcoin => 'Bitcoin-платёж';

  @override
  String get appEthereum => 'Ethereum-платёж';

  @override
  String get appTorrent => 'Торрент';

  @override
  String get appOtp => 'Ключ двухфакторной аутентификации';

  @override
  String get appSip => 'SIP-звонок';

  @override
  String get settings => 'Настройки';

  @override
  String get settingsLockScreen => 'Экран блокировки';

  @override
  String get showOverLock => 'Открывать поверх экрана блокировки';

  @override
  String get showOverLockHint =>
      'Сканировать без разблокировки. История, фото и действия всё равно попросят разблокировать.';

  @override
  String get xiaomiLockPermissionHint =>
      'На Xiaomi ещё разрешите «Экран блокировки» в настройках приложения, в разделе «Другие разрешения».';

  @override
  String get lockShortcut => 'Ярлык на экране блокировки';

  @override
  String get lockShortcutHint =>
      'Сканер в углу экрана блокировки. При смене угла ярлыки меняются местами, «Нет» возвращает те, что стояли раньше.';

  @override
  String get lockShortcutOff => 'Нет';

  @override
  String get lockShortcutLeft => 'Слева';

  @override
  String get lockShortcutRight => 'Справа';

  @override
  String get lockShortcutSetup =>
      'Нужна разовая настройка: системное разрешение, которое выдаётся только через отладку по USB или Wi-Fi.';

  @override
  String get grantWithShizuku => 'Выдать через Shizuku';

  @override
  String get shizukuNotRunning =>
      'Shizuku установлен, но не запущен. Запустите его и вернитесь сюда.';

  @override
  String get howToSetUp => 'Как настроить';

  @override
  String get grantFailed =>
      'Не удалось выдать разрешение. На Xiaomi включите «Отладка по USB (настройки безопасности)» в разделе «Для разработчиков».';

  @override
  String get grantDenied => 'Shizuku не разрешил доступ';

  @override
  String get shortcutChangeFailed => 'Не удалось изменить ярлык';

  @override
  String get lockPermissionMissing =>
      'Xiaomi пока не даёт приложению показываться на экране блокировки: разрешите «Экран блокировки» в «Других разрешениях».';

  @override
  String get autostartMissing =>
      'Автозапуск выключен: после перезагрузки ярлык пропадёт. Найдите в списке QR Scanner и включите его.';

  @override
  String get allow => 'Разрешить';

  @override
  String get turnOn => 'Включить';
}
