# QR Scanner

A simple QR code scanner for Android. Point the camera at a code and it locks onto it by itself; then
it shows what's inside and offers the right action: join the Wi-Fi network, open the link in its app,
save the contact, add the event to the calendar. It also finds codes on photos and screenshots.

No ads and no account. Codes are read on the phone itself, and the history stays on it.

<p>
  <img src="docs/photo-codes.webp" alt="A graffiti wall with five QR codes on stickers, each one framed" width="160">
  <img src="docs/photo-package.webp" alt="A parcel with two QR codes and barcodes: only the QR codes are framed" width="160">
  <img src="docs/wifi.webp" alt="A Wi-Fi code on a café table: network, security, password and a Connect button" width="160">
  <img src="docs/link.webp" alt="A link from a card on a restaurant table: open, copy, share" width="160">
  <img src="docs/location.webp" alt="A place from a QR code on a flag: coordinates, place name and Open in Maps" width="160">
</p>
<p>
  <img src="docs/email.webp" alt="An email address from a sign on a wedding table and a Send email button" width="160">
  <img src="docs/sms.webp" alt="An SMS from a sticker on a glass door: number, message and Send SMS" width="160">
  <img src="docs/app-link.png" alt="A Telegram link when Telegram is not installed: open in browser or install" width="160">
  <img src="docs/history.png" alt="The history of scanned codes" width="160">
</p>

## Download

Get `qr-scanner-<version>.apk` from the [latest release](https://github.com/Kiologyn/qr-scanner/releases/latest)
and open it on the phone. Android will ask to allow installing apps from your browser or file manager the
first time. Newer releases install over the old one and keep the history.

Android 7.0 or newer. There is no iPhone download yet.

## What it does

- **Locks onto the code.** The frame follows the code nearest to the center of the screen and opens it
  after a moment, so it doesn't grab a neighbor by mistake when there are several codes in view.
- **Photos and screenshots.** Open a picture from the gallery; if it has several codes, each one gets a
  frame and you tap the one you need.
- **The right action for the content:**

  | Code | What you can do |
  | --- | --- |
  | Link | Open, copy, share |
  | Wi-Fi | Connect, copy the password |
  | Contact (vCard, MECARD) | Add to contacts |
  | Phone, SMS, email | Call, write a message or an email |
  | Location | Open in maps |
  | Calendar event | Add to the calendar |
  | App link (Telegram, Viber, WhatsApp, Zoom, Spotify…) | Open in the app; if it isn't installed, open the web version or install it |
  | Anything else | Shown as text, ready to copy |

  The original text of any code is always one tap away.
- **Flashlight.** The button in the middle turns on the flashlight. It shines only while the camera
  scans and goes off when a code is found or another screen opens.
- **History.** The history button at the bottom left keeps the codes you scanned. Swipe one away to
  delete it. The settings are in the corner of the history screen.
- **Quick Settings tile.** Add *Scan QR* to the Quick Settings panel (pull down the notification shade →
  edit) to open the scanner from anywhere.
- **Over the lock screen.** From the lock screen the scanner opens right away, like the camera. History,
  photos and actions on a code (open a link, call, join Wi-Fi…) ask to unlock first. You can turn this
  off in the settings; then the app asks to unlock as soon as it opens. On Xiaomi phones, also allow
  *Lock screen* in the app settings under *Other permissions*.
- **Safe with odd links.** Links that could run code or reach your files are shown as text and never
  opened.
- **Your language and theme.** English, Russian, Spanish, Chinese and Japanese, light and dark, following
  the system settings. On Android 13 and newer you can pick the app's language separately in the
  system settings.

## Lock screen shortcut on Xiaomi

On Xiaomi phones with MIUI or HyperOS, the scanner can sit in a bottom corner of the lock screen,
in place of the camera or another shortcut. The lock screen editor only offers Xiaomi's own list, so
the app places the shortcut itself and puts it back after every restart. For that it needs a system
permission that an app can't ask for: it's given once over USB or wireless debugging, and it stays until
the app is uninstalled.

Before you start, on the phone:

1. Turn on *Developer options*: tap *OS version* in *About phone* seven times.
2. In *Developer options*, turn on *USB debugging* and *USB debugging (Security settings)*. Xiaomi asks for
   a SIM card and a Xiaomi account for the second one.

Then give the permission in one of two ways.

**Without a computer, with [Shizuku](https://shizuku.rikka.app/)** (Android 11 or newer, any Wi-Fi network,
the internet isn't needed):

1. Install Shizuku from Google Play and start it *via Wireless debugging*, following its instructions.
2. In QR Scanner, open the history, then the settings, and tap *Grant with Shizuku*. Allow access when
   Shizuku asks.

After that you can stop or uninstall Shizuku.

**With a computer:**

1. Install [Android Platform Tools](https://developer.android.com/tools/releases/platform-tools) and
   connect the phone with a cable. Allow debugging when the phone asks.
2. Run:

   ```
   adb shell pm grant com.kiologyn.qr_scanner android.permission.WRITE_SECURE_SETTINGS
   ```

Finally, in QR Scanner's settings choose *Left* or *Right* for the lock screen shortcut. If Xiaomi still
blocks something, the settings say so and take you straight to the switch: *Autostart* (so the shortcut
comes back after a restart) and *Lock screen* under *Other permissions* (so the scanner opens without
unlocking). When you move the scanner to the other corner, the two shortcuts swap places; *Off* puts
back both corners as they were before.

## Permissions

- **Camera:** to scan. Without it you can still open codes from photos.
- **Photos:** only the picture you pick, through the system picker.
- **Run at startup, change system settings:** only for the [lock screen shortcut on
  Xiaomi](#lock-screen-shortcut-on-xiaomi). The second one can't be granted from the phone's settings, so
  on other phones these do nothing.

## Photos in the screenshots

The photos come from [Unsplash](https://unsplash.com) and [Pexels](https://www.pexels.com); the flag is
[*QR Code flag in Groningen city*](https://commons.wikimedia.org/wiki/File:QR_Code_flag_in_Groningen_city.jpg)
by Cookie Nguyen, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), and the location
screenshot with it is under the same license. The QR codes on them were replaced with examples.

