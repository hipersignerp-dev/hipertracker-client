<p align="center">
  <img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" alt="HiperTracker" width="120">
</p>

<h1 align="center">HiperTracker</h1>

<p align="center">The phone app for <b>Hipersign ERP → HiperTracker</b>: check in / check out, live GPS for field staff and vehicles, trips, leave and expense requests. This is the Google Play version (package <code>com.hipersign.hipertracker</code>).</p>

## Install

Workers install **HiperTracker** from Google Play (link added once the app is published). Google Play keeps it up to date.

After installing:

1. Open **HiperTracker** and tap **Check In**. Read the location notice, tap **Continue**, then choose **Allow all the time** and allow **Notifications**.
2. Link the phone to the worker: either log in with their ERP username and password (⚙ Settings → **Hipersign ERP account**), or open the device in **Hipersign ERP → HiperTracker → Devices & People** and scan its **Phone setup QR** with the app (⚙ Settings → QR icon).

> Phones that have the old GitHub APK (package `org.traccar.client`) should uninstall it and install this one from Play.

## What the app does

- Sends location in the background **straight to Hipersign ERP** (`/api/method/hipertracker_position`); each phone sends its private device key
- **Check In / Check Out** with location, saved in ERP as Employee Checkin; tracking and the GPS alarm run only between the two (HiperTracker Settings)
- **GPS-off alert**: if the worker switches location off while checked in, the phone alarms and ERP alerts their head
- Trips (plan, follow, voice directions), leave and expense / petrol claims, SOS, "send location now"
- Settings protected by an optional password; setup by QR code, link or MDM

## Google Play rules this version follows

- No self-update from outside Play and no `REQUEST_INSTALL_PACKAGES`
- A clear in-app notice (`lib/location_disclosure.dart`) before Android asks for background location; nothing is asked if the worker declines
- Marked as a staff monitoring app (`isMonitoringTool` = `enterprise_management` in the manifest); keep this in every version
- Tracking never runs without its notification: if notifications are off, it doesn't start
- Privacy policy link on the sign-in screen, the location notice and More (`lib/privacy_policy.dart`)
- HTTPS only (`network_security_config.xml`)
- No full-screen-intent permission; no Firebase or third-party analytics
- Targets Android 16 (API 36)

## Building for Google Play

`.github/workflows/play.yml` builds the signed App Bundle (`.aab`). Run it from **Actions → Build HiperTracker for Google Play → Run workflow** (or push a tag like `v1.0.1`), then download **HiperTracker-play** from the run and upload the `.aab` in Play Console.

It needs these repository secrets (the Play **upload key**):
`HT_KEYSTORE_BASE64`, `HT_KEYSTORE_PASSWORD`, `HT_KEY_ALIAS`, `HT_KEY_PASSWORD`.

Version codes are `2000 + run number`, so every build is higher than the last.

Local build:

```shell
flutter pub get
flutter build appbundle --release
```

## License

Based on [Traccar Client](https://github.com/traccar/traccar-client) by Anton Tananaev. Apache License, Version 2.0. See [LICENSE.txt](LICENSE.txt).
