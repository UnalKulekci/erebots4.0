# Erebots mobile app

A Flutter app to chat with Erebots assistants. It runs on **Android** and **Windows**.

The user chooses an assistant, signs in with Keycloak, and chats with it. Each
assistant is a separate Erebots instance, with its own server and its own login.

## What the app can do

- **Choose an assistant** before signing in. You can add an assistant by typing
  its server address (the app finds its Keycloak address by itself), and remove one.
- **Sign in and create an account** with Keycloak (OAuth 2.0 + PKCE). The
  password is typed on the Keycloak page, never in the app.
- **Chat**: send a message and see the answer word by word while it arrives
  (`POST /api/chat/stream`, Server-Sent Events).
- **Old messages** are loaded when the chat opens (`GET /api/chat/history`).
- **Sign out** with the button on the Chat page or in Settings.

## How it works

```
App  ──1. sign in──▶  Keycloak (iss)        e.g. https://app1-auth.erebots.local
     ◀──2. token────
App  ──3. message + token──▶  Erebots server (url)   e.g. https://app1.erebots.local
     ◀──4. answer (SSE)──────
```

The server checks the token with Keycloak before it answers.

## Files

| File | What it does |
|------|--------------|
| `lib/main.dart` | Starts the app. On Android (debug) it also loads the local mkcert certificate. |
| `lib/assistant.dart` | The list of assistants (`name`, `url`, `iss`, `clientId`) and `findKeycloak()`. |
| `lib/assistant_picker_page.dart` | First page: choose, add or remove an assistant. |
| `lib/auth.dart` | Keycloak login with the `oidc` package. One login per assistant. |
| `lib/welcome_page.dart` | Sign in and Create account buttons. |
| `lib/chat_page.dart` | Sends messages and shows the answers and the old messages. |
| `lib/my_chats_drawer.dart` | Side panel with the chat list and the New chat button. |
| `lib/settings_page.dart` | Account, theme and about, and Sign out. |

## Before you run it

1. **The Erebots stack runs locally.** First follow [docs/deployment.md](../../docs/deployment.md)
   (Docker, mkcert, hosts file, `.env`).
2. **Start the Erebots instances** (see below).
3. **Keycloak is set up for the app** (see below).
4. **The assistants in `lib/assistant.dart` point to your servers.** Change `url`
   and `iss` if your names are different.

### Erebots instances

In the app every assistant is a separate Erebots instance. I used two instances,
started with the multi-instance script from my supervisor
(`scripts/multi-instance.sh` and `docker-compose.instance.yaml`; they are not
in this repository yet). Each instance gets its own API, its own database and
its **own Keycloak**. Each Keycloak imports `keycloak/erebots-realm.json`, so
the realm is called `erebots` in both.

The script gives `*.localhost` names by default. For the app I used
`*.erebots.local` names instead:

```bash
scripts/multi-instance.sh up app1=app1.erebots.local app2=app2.erebots.local
```

This gives `app1.erebots.local` + `app1-auth.erebots.local` and
`app2.erebots.local` + `app2-auth.erebots.local`. Two reasons:

- the mkcert certificate is made for `*.erebots.local`;
- in the Android emulator, `localhost` is the emulator itself, so `*.localhost`
  names never reach the PC.

The script already does some Keycloak work for each instance: it imports the
realm, sets the secret of the `erebots-internal` client and adds the instance's
web addresses to the client in `keycloak_client_id`.

With the normal `docker-compose.yaml` (one instance) the names are
`app.erebots.local` and `auth.erebots.local`.

### Keycloak setup

The realm in `keycloak/erebots-realm.json` has no client for the app, and
registration is off. The script does not change this, so do these steps in the
**admin console of every instance**, for example
`https://app1-auth.erebots.local/admin` and `https://app2-auth.erebots.local/admin`
(user `admin`, password `admin`). Choose the realm `erebots`.

1. **The `erebots-mobile` client for the app.** *Clients → Create client*:
   - Client ID: `erebots-mobile`
   - *Client authentication* off (public client: the app cannot keep a secret)
   - *Standard flow* on
   - PKCE method `S256` (*Settings → Capability config*)
   - Valid redirect URIs and Valid post logout redirect URIs:
     - `ch.hevs.erebots.erebotsapp:/callback` (Android; no `_`, it is not
       allowed in a URI scheme)
     - `http://localhost:4100/callback` (Windows)
2. **Registration on**, so that *Create account* works: *Realm settings → Login →
   User registration*.
3. **Erebots accepts tokens of this client.** In `.env` set:
   ```
   keycloak_client_id=erebots-mobile
   ```
   Then run `scripts/multi-instance.sh up` again, so the instances read it.
   The server only accepts tokens of the client in `keycloak_client_id`.
   If it is still `erebots-webapp`, the chat answers `401`.
   Do this **after** step 1: the script stops with "Keycloak client ... not
   found" when the client does not exist yet.

## Run it

```powershell
cd mobile/erebots_app
flutter pub get
```

**Windows:**

```powershell
flutter run -d windows
```

Windows needs Developer Mode on, and the "C++ ATL" component in Visual Studio
(for `flutter_secure_storage`, used by the `oidc` package).

**Android emulator:** the emulator needs extra setup (hosts file and mkcert
certificate). See [android-emulator-setup.md](android-emulator-setup.md). Then:

```powershell
flutter run
```

## Tests

```powershell
flutter analyze
flutter test
```

There is only one widget test for now (`test/widget_test.dart`: the Welcome page
shows the app name and the tagline). Tests for login, the assistant list and the
chat are not written yet. They need a fake Keycloak and a fake Erebots server.

## Not done yet

These parts are only in the design for now, as discussed in the meetings:

- **New chat** shows a "Coming soon" message. The backend keeps only one chat
  per user, so more chats need a backend change.
- **Settings**: the user name, the theme choice and the server address are
  placeholders, and **Manage account** does nothing yet. Only **Sign out** works.
- The **assistant list** is saved only while the app is open. A new assistant
  is gone after a restart.
- **Tests**: only the Welcome page has a test (see [Tests](#tests)).
