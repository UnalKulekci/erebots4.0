# Android emulator setup (local development)

These are the steps I followed to run the app on the Android emulator with the
local Erebots stack (Docker, Keycloak, mkcert). You only need this on your own
computer. A real published app does not need any of this.

## Before you start

First the app should work on Windows. For that, follow
[docs/deployment.md](../../docs/deployment.md). It explains how to:

- install mkcert (`mkcert -install`),
- make the `*.erebots.local` certificate,
- add the `*.erebots.local` names to the hosts file of your PC.

The emulator needs the same things, but inside the emulator. This file shows how.

You also need:

- An emulator (AVD) with a **Google APIs** image. Not **Google Play**, because
  `adb root` does not work on Google Play images.
- `emulator.exe` and `adb.exe`. They come with the Android SDK. If they are
  not on your `PATH`, use the full path like in the commands below.

## Why it does not work without setup

On Windows the login works. In the emulator it did not, and I saw these errors:

```
OidcException: Couldn't fetch the discoveryDocument
  SocketException: Failed host lookup: 'app1-auth.erebots.local'
```
```
HandshakeException: CERTIFICATE_VERIFY_FAILED: unable to get local issuer certificate
```

There are two reasons:

1. **The emulator does not know the names.** `app1-auth.erebots.local` is only
   in the hosts file of Windows. The emulator is like a separate phone, it has
   its own hosts file. Also, `127.0.0.1` inside the emulator is the emulator
   itself, not the PC.
2. **The emulator does not trust the mkcert certificate.** And there are two
   places to fix this:
   - Chrome (the login page opens in Chrome) uses the Android certificates.
   - The Flutter app (Dart) has its own list and does not look at the Android ones.

So we need 3 fixes: hosts file, certificate in Android, certificate in Dart.

## Step 1: Start the emulator

`/etc/hosts` is a system file. To change it, the emulator must start with
`-writable-system`.

See the list of emulators:

```powershell
& "$env:LOCALAPPDATA\Android\sdk\emulator\emulator.exe" -list-avds
```

Start one (write your AVD name):

```powershell
& "$env:LOCALAPPDATA\Android\sdk\emulator\emulator.exe" -avd <AVD_NAME> -writable-system
```

This terminal stays busy. Open a second terminal for the next steps.

## Step 2: Get root and make /system writable

```powershell
$adb = "$env:LOCALAPPDATA\Android\sdk\platform-tools\adb.exe"
& $adb root
& $adb remount
```

- `adb root`: adb runs as root on the emulator.
- `adb remount`: now we can write to `/system`.

If `remount` says you need to reboot, run `& $adb reboot`. When the emulator
is open again, run `adb root` and `adb remount` one more time.

## Step 3: Change the hosts file of the emulator

Make a file `emulator-hosts` somewhere outside the repository:

```
127.0.0.1       localhost
::1             ip6-localhost
10.0.2.2        app1.erebots.local
10.0.2.2        app1-auth.erebots.local
10.0.2.2        app2.erebots.local
10.0.2.2        app2-auth.erebots.local
```

Send it to the emulator and check it:

```powershell
& $adb push emulator-hosts /system/etc/hosts
& $adb shell cat /etc/hosts
```

### What are these lines?

**`localhost` lines:** these are already in Android. We keep them, because
`push` replaces the whole file.

**`10.0.2.2`:** this is not a DNS setting. It is a fixed address of the Android
emulator. From inside the emulator, `10.0.2.2` means `127.0.0.1` of your PC.
It is the same on every computer. Only these are different:

**The names:** write the names the app uses. You find them in
`lib/assistant.dart` (`url` and `iss`). Every Erebots instance has two names:

| Name | What is it? | In `assistant.dart` | Used for |
|------|-------------|---------------------|----------|
| `app1.erebots.local` | Erebots server (API) | `url` | sending messages, loading old messages |
| `app1-auth.erebots.local` | Keycloak (login) | `iss` | sign in, create account, tokens, sign out |

`app2` and `app2-auth` are the same for the second instance. You need both names:
without the `-auth` one the login does not work, without the other one the chat
does not work.

In my setup there are two instances (`app1`, `app2`). The normal
`docker-compose.yaml` of the project has only one, with these names:

```
10.0.2.2        app.erebots.local
10.0.2.2        auth.erebots.local
```

If you add a new name, add it to this file too. The mkcert certificate is for
`*.erebots.local`, so it works for names like `abc.erebots.local`, but not for
`a.b.erebots.local`.

## Step 4: Certificate for Chrome (login page)

`mkcert -install` made a root certificate on your PC (see
[docs/deployment.md](../../docs/deployment.md#prerequisites)). This shows the folder:

```powershell
mkcert -CAROOT
```

Send `rootCA.pem` from this folder to the emulator:

```powershell
& $adb push "<CAROOT folder>\rootCA.pem" /sdcard/Download/rootCA.pem
```

In the emulator go to **Settings → Security & privacy → More security settings →
Encryption & credentials → Install a certificate → CA certificate** and choose
`Download/rootCA.pem`. The names in the menu can be a bit different on other
Android versions.

## Step 5: Certificate for the Flutter app (Dart)

Copy the same `rootCA.pem` to:

```
mobile/erebots_app/assets/certs/rootCA.pem
```

This folder is in `.gitignore`. The certificate is only for your computer, so
don't commit it.

Copy only `rootCA.pem` into this folder, never `rootCA-key.pem`. Every file in
`assets/certs/` is packed into the app.

`main.dart` loads it, only in debug mode and only on Android.
This code was written with help from Claude (AI assistant):

```dart
if (kDebugMode && Platform.isAndroid) {
  try {
    final cert = await rootBundle.load('assets/certs/rootCA.pem');
    SecurityContext.defaultContext
        .setTrustedCertificatesBytes(cert.buffer.asUint8List());
  } catch (e) {
    print('Certificate not found: see android-emulator-setup.md (Step 5)');
  }
}
```

## Every time you start

The hosts file and the certificate stay in the emulator. But you must start the
emulator with `-writable-system` every time. `flutter emulators --launch` does
not do this, so use:

```powershell
& "$env:LOCALAPPDATA\Android\sdk\emulator\emulator.exe" -avd <AVD_NAME> -writable-system
```

Check the hosts file:

```powershell
& "$env:LOCALAPPDATA\Android\sdk\platform-tools\adb.exe" shell cat /etc/hosts
```

If you see only `localhost`, do step 2 and step 3 again. Then:

```powershell
cd mobile/erebots_app
flutter run
```

## Common problems

| Error | Why | Fix |
|-------|-----|-----|
| `Failed host lookup: '...erebots.local'` | The emulator does not know the name. | Start with `-writable-system` and check the hosts file (step 1 and 3). |
| `CERTIFICATE_VERIFY_FAILED` in the Flutter log | Dart does not trust the certificate. | Check `assets/certs/rootCA.pem` and use a debug build (step 5). |
| `NET::ERR_CERT_AUTHORITY_INVALID` on the login page | Chrome does not trust the certificate. | Install the certificate in Android (step 4). |
| `adbd cannot run as root in production builds` | The emulator has a Google Play image. | Make a new AVD with a Google APIs image. |
| `Connection refused` | Nothing answers on the PC. | Is Docker running? Are the Erebots instances running? |
| The emulator hangs when it starts | Old snapshot. | Add `-no-snapshot-load` to the start command. |

---

*Note: I set up and tested these steps on my own computer (Windows 11, Android
emulator with API 37, Google APIs image). Claude (AI assistant) helped me write
and structure this guide.*
