# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.4.22] - 2027-01-01
- Fixed: A client certificate can now be sent with its intermediate certificates, for servers that need them to verify it: create `HAConnectionInfo` with a `clientCredential`. `clientIdentity` works as before.
- Fixed: An error whose translation has placeholders is no longer reported as `invalid_error_response`, which lost its code and message.
- Added: `HAError.ExternalError` has the error's `translationDomain`, `translationKey` and `translationPlaceholders`.

## [0.4.21] - 2026-11-05
- Changed: Removed the Starscream dependency. Every WebSocket connection now uses `URLSessionWebSocketTask`, the transport mTLS connections already used. CocoaPods users no longer need the Starscream fork in their Podfile.
- Changed: When no `evaluateCertificate` is provided, the server certificate is now validated with the system's default trust evaluation. Previously, connections without a client identity accepted any server certificate in that case.

## [0.4.20] - 2026-11-05
- Fixed: The WebSocket connection could stay stuck in `connecting` indefinitely when the connect never completed or failed, leaving every queued command waiting. Connecting and authenticating now each have a 30-second deadline, after which HAKit drops the attempt and retries with the usual backoff.

## [0.4.19] - 2026-10-10
- Fixed: WebSocket connections dropping every ~56 seconds against Home Assistant 2026.10 with "Received frame with non-zero reserved bits". Bumps Starscream to 4.0.10, which no longer sets the permessage-deflate compressed bit on control frames (the pong replying to the server's heartbeat ping), as RFC 7692 requires and aiohttp 3.14.4 now enforces.

## [0.4.18] - 2026-07-07
- Fixed: mTLS connections now use `URLSessionWebSocketTask`, which supports TLS 1.3 and presents the client certificate through the standard `URLSession` authentication challenge. Previously the WebSocket used the deprecated CFStream stack, which failed against servers that require TLS 1.3 and forced a TLS handshake on plain-`http` URLs.
- Changed: Raised the minimum deployment targets to iOS 13, macOS 10.15, tvOS 13, and watchOS 6, and removed the legacy CFStream (`FoundationTransport`) client-certificate fallback that those older versions relied on.

## [0.4.17] - 2026-06-30
- Added: `HAKit+PromiseKit` and `HAKit+Mocks` are now exposed as Swift Package Manager library products, so SPM consumers can depend on them directly (previously only reachable through the CocoaPods subspecs).

## [0.4.16] - 2026-06-17
- Fixed: WebSocket compression (permessage-deflate) frames failing to decode on watchOS — the watch now connects without compression, fixing dropped connections to servers that negotiate it.

## [0.4.15] - 2026-06-16
- Added: mTLS client certificate support on watchOS (`HAConnectionInfo` now accepts a `clientIdentity` provider on all platforms).

## [0.4.14] - 2026-04-15
- Fixed: Skip invalid `HAEntity` items when decoding arrays so valid entities can still be returned.

## [0.4.13] - 2026-03-24
- Fix: Bump Startscream, capture strong Swift references to the streams before clearing the
instance vars, then hold them alive in a trailing workQueue.async block.
Since workQueue is serial, this block executes only after all previously-
queued stream-event callbacks complete, at which point ARC safely
releases the streams.

## [0.4.12] - 2026-02-26
- Added: URLSession optional parameter to `HAConnectionInfo` for custom configuration, e.g. for mTLS support.

## [0.4.11] - 2026-02-24
- Fixed: Memory leak caused by NWPathMonitor not being cancelled

## [0.4.10] - 2026-02-24
- Added: mTLS support

## [0.4.9] - 2025-12-31
- Fixed: HAEntity attributes update

## [0.4.8] - 2025-11-26
- Changed: Prevent connection retry after invalid credentials.

## [0.4.7] - 2025-11-10
- Changed: Update get_services to handle optional name and description.

## [0.4.6] - 2025-11-10
- Changed: Add timeout to retry logic when performing a request.

## [0.4.5] - 2025-09-09
- Fixed: Standard-compliant parsing of Content-Type header, 'allowing application/json; charset=utf-8' and variations.

## [0.4.4] - 2024-12-05
- Changed: Differentiate cache also by data provided (e.g. domain filter for states)

## [0.4.3] - 2024-12-03
- Changed: Allow passing data to entities state subcription, so you can filter what you want to receive

## [0.4.2] - 2024-04-22
- Changed: Avoid JSON cache by JSONSerialization NSString

## [0.4.1] - 2024-04-03
- Added: Typed request to send Assist audio data to Assist pipeline
- Changed: Use of forked StarScream which fixes usage of URLSession

## [0.4] - 2024-03-06
- Added: REST API calls can now be issued.
* Added: `HAConnectionInfo` can now provide a closure to handle SecTrust (TLS certificate) validation other than the default.
- Changed: `HARequestType` is now an enum of `webSocket` and `rest`. The command value for REST calls is the value after 'api/', e.g. 'api/template' has a type of `.rest(.post, "template")`.
- Changed: `HAData` now includes a `primitive` case to express non-array/dictionary values that aren't `null`.
- Changed: WebSocket connection will now enable compression.
- Fixed: Calling `HAConnection.connect()` and `HAConnection.disconnect()` off the main thread no longer occasionally crashes.
- Removed: Usage of "get_states"
- Added: More efficient API "subscribe_entities" replacing "get_states"

## [0.3] - 2021-07-08
- Added: Subscriptions will now retry (when their request `shouldRetry`) when the HA config changes or components are loaded.
- Changed: `HAConnectionInfo` now has a throwing initializer. See `HAConnectionInfo.CreationError` for details.

## [0.2.2] - 2021-05-01
- Added: Allow overriding `User-Agent` header in connection via `HAConnectionInfo`.
- Fixed: `Host` header now properly excludes port so we match URLSession behavior.
- Fixed: Services now load successfully for versions of HA Core prior to 2021.3 when `name` was added.

## [0.2.1] - 2021-04-05
- Changed: `HAGlobal`'s `log` block now contains a log level, either `info` or `error`.
- Fixed: Failed populate requests no longer crash when a later subscription is updated.
- Fixed: The error log from a failed `HACache<T>` populate now contains more information.
- Fixed: Dates from HA which lack milliseconds no longer fail to parse.

## [0.2.0] - 2021-04-04
- Added: `HACache<T>` which can send requests and subscribe to events to keep its value up-to-date.
- Added `HACachesContainer` accessible as `connection.caches` which contains built-in caches.
- Added: `connection.caches.states` which contains and keeps up-to-date all entity states.
- Added: `connection.caches.user` which contains the current user.
- Added: Optional `PromiseKit` target/subspec.
- Added: Optional `HAMockConnection` target/subspec for use in test cases.
- Added: `connectAutomatically` parameter to connection creation. This will call `connect()` when requests are sent if not connected.
- Added: `.getServices()` typed request.
- Added: `.getStates()` typed request.
- Changed: Swapped to using the custom (not URLSession) engine in Starscream to try and figure out if URLSession is causing connectivity issues.
- Changed: `attributes` and `context` on `HAEntity` are now represented by parsed types.
- Changed: Many internal cases of JSON parsing and decoding are now done off the main thread.
- Changed: Events to unknown subscriptions (that is, a logic error in the library somewhere) no longer unsubscribe as this was sending erroneously during reconnects.
- Fixed: Calling `connect()` when already connected no longer disconnects and reconnects.
- Fixed: Calling `cancel()` on a subscription more than once or on a non-retried subscription sends multiple unsubscribe requests.
- Fixed: Disconnections silently occurred due to e.g. suspension; pings are now sent regularly to make sure the connection really is active.

## [0.1.0] - 2021-03-05
Initial release.

<!--
Types of changes

- Added for new features.
- Changed for changes in existing functionality.
- Deprecated for soon-to-be removed features.
- Removed for now removed features.
- Fixed for any bug fixes.
- Security in case of vulnerabilities.
-->
