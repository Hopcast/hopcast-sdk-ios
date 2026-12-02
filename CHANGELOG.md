# Changelog

## 0.7.2 — 2026-12-03

Bug fix release. **The API is unchanged** (no declaration added, removed or changed) and no new `Info.plist` key
is needed; one behaviour change in sending. Also ships the Watch Together fixes prepared as 0.7.1, which was never
published separately.

### Sending to a nearby device that is not connected yet

- **`trySendFiles` / `sendFiles` now connect to the recipient themselves.** They used to refuse with
  `.noConnectedRecipient` (apps showed "recipient unreachable") when the recipient came from the discovery list
  but no link was open. The SDK now connects to such a recipient (as `inviteNeighbors` does), the call returns
  `.started(transferId)`, and the transfer starts once the link is up.
- **At most 25 s.** A recipient still not linked after 25 s fails alone with `.failed` +
  `transferFailed(reason: .connectionTimeout)`; the other recipients are served. In a send mixing connected and
  not-yet-linked recipients, the invitation leaves for all of them together, so connected recipients may wait up
  to 25 s.
- **`.noConnectedRecipient` now means that none of the recipients is connected or discovered.**
- **Calling `inviteNeighbors` before sending is no longer needed.** It stays available, e.g. to open links ahead
  of time for `sendBytes`.
- For a recipient that is not linked yet, the "too large for Bluetooth" check happens once it is linked: that
  recipient then fails with `transferFailed(reason: .tooLargeForBluetooth)` instead of the send being refused.
- Same behaviour as Android SDK 0.7.2.

### Watch Together

- More stable leadership when some phones are only in range of other guests: they stay in sync, keep control of
  playback and no longer report the leading device as lost or take the lead over.
- A guest joining through another participant no longer briefly reports the leading device as lost.
- A phone that was out of range for a while and comes back now follows the group instead of taking the whole
  group over.
- Fewer false "host lost" reports with an unsteady connection, and none while the media keeps flowing from the
  leading device over a busy connection.
- Two devices that both took the lead converge on one, with every participant following it; playback controls
  keep working during the switch, and "Stop for everyone" always reaches everyone.
- A host that crashed or walked away leaves the participant list (and the participant count of the invitation),
  and newcomers are served by the remaining devices.
- Paused devices show the same frame; play and seek start on every device at the same moment.
- A play, pause or seek issued once is applied once, even when it reaches the leading device twice.
- A device no longer reports that it needs a server while a nearby device of the same platform is about to send
  it the media.
- Lower memory and network use when a guest asks repeatedly for the same parts of the media; parts a guest no
  longer needs are no longer sent.
- Devices sharing a server stream split the download again before their fast connection is up.
- Buffering while paused is no longer reported as a playback stall; participants' statistics survive a change of
  leading device.

### Compatibility

- Compatible with 0.7.0 and 0.6.x devices. The Watch Together improvements apply fully when the devices involved
  run iOS 0.7.2 or Android 0.7.2.
- Android SDK 0.7.2 also supports Watch Together: iPhones and Android phones can share a session (each platform
  needs one device with server access to the media or a same-platform device that holds it, as in 0.7.0).

## 0.7.0 — 2026-11-26

### Highlights

- **Watch Together.** Nearby devices watch **one media in sync**. One device hosts a local file or an HTTP(S)
  stream; nearby devices get an invitation ("Alice is watching *Movie* — Join"), join, open a local playback
  URL in the app's own player and follow the shared play, pause, seek and rate. Any participant can control
  playback.
- **The media is shared between nearby devices.** For a server stream, the origin is downloaded about once for
  the whole group; for a local file, guests receive copies from nearby devices. Received media is checked for
  corruption.
- **The session survives the leading device.** If the device that leads playback leaves the session
  (`leave()`), it hands the lead over at once: the others get `masterChanged`, with no `hostLost` and no pause.
  If it locks, crashes or goes out of range, playback continues and another participant takes the lead within
  seconds. The original host can come back and take the lead again.
- **Leave or stop for everyone.** `leave()` takes only this device out; `end()` stops playback for everyone and
  can be called by any participant (host, lead or guest). The others get
  `.ended(.endedBy(participantId:name:))`, so the app can show who stopped.
- **Several sessions nearby.** `WatchTogether.invitations` lists every nearby session in discovery order, and
  `WatchTogetherInvitation.participantCount` tells how many devices each one has (`nil` when unknown).
- **Credentials stay on the device.** HTTP headers given for an origin are sent only to that origin, never to
  other participants, never logged. Each guest can use its own URL and credentials for the same media.
- **Player-agnostic.** `PlayerClock` drives AVPlayer, VLCKit or any other player; `WatchTogetherCoarseClock`
  smooths players that report their time coarsely.
- **Dashboard and energy accounting.** `session.stats` and `session.counters`.
- **Opt-in.** Off by default; enable it with `HopcastSDK.Builder.setWatchTogetherEnabled(true)`. Requires
  provisioning.
- **Also ships the SDK key kill switch (planned 0.6.1, never published separately).** When the backend revokes
  the SDK key, the SDK shuts down for good, purges its credentials and notifies the app once. New:
  `HopcastSDK.isDisabled`, `HopcastSDK.setSdkDisabledListener(_:)`, `SdkDisabledReason`,
  `HopcastIdentityError.sdkDisabled`. A build shipping a new SDK key brings the SDK back through `provision`.

### API additions

New, namespaced `WatchTogether*`: `WatchTogether` (`host`, `join`, `setInvitationListener`, `invitations`,
`currentSession`, `isAvailable`), `WatchTogetherSession`, `WatchTogetherSource` / `WatchTogetherHTTPSource`,
`WatchTogetherMedia`, `WatchTogetherOptions`, `WatchTogetherInvitation`, `WatchTogetherSessionInfo`,
`WatchTogetherParticipant`, `WatchTogetherState`, `WatchTogetherEndReason`, `WatchTogetherError`,
`WatchTogetherEvent`, `WatchTogetherListener`, `WatchTogetherInvitationListener`, `PlayerClock`,
`WatchTogetherCoarseClock`, `WatchTogetherByteCounters`, `WatchTogetherPeerStats`, `WatchTogetherFlow`,
`WatchTogetherStats`, `HopcastSDK.Builder.setWatchTogetherEnabled(_:)`. Kill switch: `HopcastSDK.isDisabled`,
`setSdkDisabledListener(_:)`, `SdkDisabledListener`, `SdkDisabledReason`, `HopcastIdentityError.sdkDisabled`.
Reference: [docs/API.md](docs/API.md) § 10.

### Compatibility

- **The 0.6.x API is unchanged**: no declaration was removed or changed. An app that does not call
  `setWatchTogetherEnabled(true)` behaves exactly as on 0.6.x, and the device does not take part in nor announce
  Watch Together.
- **No new `Info.plist` key.** The 0.6.0 requirements (Bluetooth, local network, Bonjour service, background
  modes) are enough.
- Devices on 0.6.x keep exchanging files and messages with 0.7.0 devices as before; they do not take part in
  Watch Together sessions.
- While a device hosts, takes part in or listens for Watch Together sessions, the SDK connects to nearby Watch
  Together devices automatically.
- Public enums are not frozen: keep `@unknown default`.

### Known limits

- **Data between devices only over fast local links.** A device reachable only over Bluetooth gets playback
  control but no media.
- **Mixed iPhone / Android sessions**: each platform needs one device with server access to the media or a
  same-platform device that holds it. Playback control works across platforms.
- One session per device at a time. Sources: a local file, or an HTTP(S) origin that honours byte ranges.
- Watch Together is a foreground feature: call `resumeAfterForeground()` when the app becomes active again.
- Validated on simulators and on three real iPhones (local file, pause / resume / seek, host leaving, shared
  server stream, stop for everyone from the host or a guest, two sessions nearby seen from a third device). Not
  yet validated on real devices: more than two devices in one session, long background suspension, and sessions
  mixing iPhone and Android.

## 0.6.0 — 2026-11-04

### Highlights

- **One automatic mode, nothing to choose.** Bluetooth LE for discovery, wake-up, messages and small files;
  peer-to-peer Wi-Fi (Network.framework / AWDL, TLS-PSK) for large files between iPhones, switched on silently.
  Phones find and link to each other **in the background, screen locked, and after the system terminated the
  app** (CoreBluetooth state restoration relaunches it).
- **iPhone ↔ Android.** The Bluetooth protocol is shared with the Android SDK 0.6.0: discovery, messages
  (`sendBytes`) and files up to the Bluetooth cap work across platforms. There is no Wi-Fi between iPhone and
  Android: a larger file is refused with a precise reason.
- **The SDK imposes its requirements.** `build()` checks the `Info.plist` (Bluetooth usage, Bluetooth background
  modes, local network usage, Bonjour service) and, if anything is missing, does not start its engine and reports
  `HopcastSDK.integrationError` (`HopcastIntegrationError.missing: [IntegrationRequirement]`), or throws from
  `buildOrThrow()`. No silent fallback.
- **The SDK proposes, the app decides.**
  - `peerInfo(endpointId:)` / `PeerLinksListener`: platform, links, the largest file sendable now
    (`maxFileBytes`), whether a larger one can wait for Wi-Fi (`canUpgradeToWifi`), foreground state, and the
    peer's human name in online / hybrid mode (`alias`).
  - `trySendFiles` → `SendFilesResult` with a typed `SendRefusalReason` (`notReady`, `sourceUnreadable`,
    `noConnectedRecipient`, `tooLargeForBluetooth`): a refused send creates nothing and emits nothing.
  - **"Too large for Bluetooth" is always explicit**: up front (`refused(tooLargeForBluetooth)`), through the
    legacy `sendFiles` (id + `transferFailed(tooLargeForBluetooth)`), and after the start
    (`TransferErrorReason.tooLargeForBluetooth` when the recipient's Wi-Fi is off or Wi-Fi is lost).
  - Precise failure reasons per recipient (`invitationRejected`, `peerDisconnected`, `sourceUnreadable`,
    `connectionTimeout`, `tooLargeForBluetooth`…) and a `cancelTransfer` that covers every sender-side state.
- **Large payloads wait for Wi-Fi instead of failing.** Between iPhones reachable only over Bluetooth, the
  receiver is woken (`onPendingPayload`, once per transfer, also on a background relaunch: post a notification)
  and fetches the file over Wi-Fi in a ~25 s background window (`setBackgroundWifiUpgrade`, default on) or when it
  returns to the foreground; the sender is told (`onOutgoingPendingPayload`).
- New: `sendBytes` + `setOnAppBytesReceivedListener` (≤ 24 000 bytes), `setBluetoothMaxFileBytes`,
  `connectedPeers`, `offlineTransport` (read-only diagnostics).


### Compatibility

- No public declaration of 0.4.1 was removed or changed (checked against the 0.4.1 `.swiftinterface`).
- **Links changed**: 0.4.1 used MultipeerConnectivity; 0.6.0 does not see a 0.4.1 phone. During a mixed-version
  rollout, the deprecated `.setOfflineTransport(.both)` / `.multipeer` keeps talking to 0.4.1 phones (no
  Bluetooth, no Android). See [Migrating from 0.4.1](README.md#4-migrating-from-041).
- **New mandatory `Info.plist` entries** (Bluetooth usage, background modes): without them the engine does not
  start.
- A rejected invitation now ends in `failed` + `transferFailed(invitationRejected)` for that recipient (0.4.1:
  `cancelled`).
- `TransferErrorReason` gains `connectionTimeout` and `tooLargeForBluetooth`; keep `@unknown default`.
- Full list and cross-platform table: [docs/API.md](docs/API.md).

### Integration requirements (checked by `build()`)

`NSBluetoothAlwaysUsageDescription`, `UIBackgroundModes` = `bluetooth-central` + `bluetooth-peripheral`,
`NSLocalNetworkUsageDescription`, `NSBonjourServices` = `_<serviceId>._tcp`. Build the SDK and register the
listeners in `application(_:didFinishLaunchingWithOptions:)` on every launch.

### Known limits

- Files over Bluetooth: **256 KiB per send** by default (0…2 MiB), 7–20 s per 256 KiB. End-to-end padding added by
  the app counts toward the cap.
- No Wi-Fi between iPhone and Android: larger files to an Android peer are refused (`tooLargeForBluetooth`); the
  app shrinks them or gives up.
- No sustained peer-to-peer Wi-Fi in the background (iOS stops Network.framework); only the short wake window.
- A force-quit app (swiped away by the user) is not relaunched by Bluetooth until the user opens it.
- The Bluetooth link is not encrypted (protocol v1); Network.framework uses TLS-PSK. Encrypt private content end to
  end in the app.
- Android advertisements use the Bluetooth SIG test company ID `0xFFFF` (provisional).
- Swift 6 language mode: listener protocols are not actor-annotated yet; use `@preconcurrency` conformances.
- Not measured yet: iPhone ↔ iPhone discovery with both apps in the background for a long time (overflow area),
  meshes larger than 7 links.


## 0.4.1 — 2026-08-18

- Example app fully translated to English.
- README: where to obtain the SDK key (account management console).
- No SDK code change (binary rebuilt as 0.4.1).

## 0.4.0 — 2026-08-18

- First public binary distribution (`HopcastKit.xcframework`).
- Online mode: cloud-orchestrated device-to-device delivery (needs/has, automatic
  transfers, FCM wake-up).
- Offline mode: manual AirDrop-like discovery, connection and file transfer, fully
  functional without internet.
- Exchange reporting for both modes.

The repository ships a complete SwiftUI example app (`Example/`) exercising both modes;
see the README integration guide.
