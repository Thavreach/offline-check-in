# Offline check-in

Two tablets record the same fictional guest in one practice session. The first tablet loses its connection. The second reaches the server first. Run the example to see which assembly point the tablets agree on after they reconnect.

## Run

Use Dart 3. No packages, project credentials or network requests are needed.

```sh
dart demo.dart
dart test.dart
```

Expect point C, a count of one and one audit entry. The tests also simulate a lost response after the server accepts a write, a mismatched receipt and a new session.

## What the example isolates

The ledger uses the session and person as a single key. The server keeps the first point it accepted. The tablet removes a queued request only after a matching receipt. A retry can therefore recover the original result even if the connection failed after the write.

This teaching model uses serial calls and in-memory maps. Restarting the process loses the queue. A deployed system would also need durable storage, a shared atomic write boundary, authentication, authorisation, session validation and a process to correct mistakes. The model does not measure performance or establish suitability for emergency use.

A standalone example for Reach Bou, prepared with Codex assistance. All data are fictional. It contains no coursework source, institute records or Firebase configuration.
