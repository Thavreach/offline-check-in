import 'check_in.dart';

int passed = 0;
void check(bool ok, String description) {
  if (!ok) throw StateError(description);
  passed++;
  print('PASS  $description');
}

void main() {
  final server = Ledger();
  final a = Tablet();
  final c = Tablet();
  const key = (session: 'first', person: 'guest-7');
  const tap = (key: key, point: 'A');

  a.tap(tap);
  a.tap(tap);
  check(a.pending == 1 && server.total == 0, 'Two offline taps queue once');
  c.tap((key: key, point: 'C'));
  c.sync(server.accept);
  a.sync(server.accept);
  check(
    a.confirmed(key) == c.confirmed(key) && a.confirmed(key)?.point == 'C',
    'First accepted point wins on both tablets',
  );
  check(
    server.total == 1 && server.audit.length == 1 && a.pending == 0,
    'One check-in and one audit entry after reconnecting',
  );

  const later = (session: 'second', person: 'guest-7');
  a.tap((key: later, point: 'A'));
  try {
    a.sync((attempt) {
      server.accept(attempt);
      throw StateError('Acknowledgement lost');
    });
  } on StateError catch (e) {
    if (e.message != 'Acknowledgement lost') rethrow;
  }
  check(
    a.pending == 1 && server.total == 2,
    'Unacknowledged write stays queued',
  );
  a.sync(server.accept);
  check(
    server.total == 2 && server.audit.length == 2 && a.pending == 0,
    'Retry is safe and a second session counts separately',
  );

  const other = (session: 'second', person: 'guest-8');
  a.tap((key: other, point: 'A'));
  try {
    a.sync((_) => tap);
  } on StateError catch (e) {
    if (!e.message.toString().startsWith('Receipt')) rethrow;
  }
  check(a.pending == 1 && a.confirmed(other) == null, 'Wrong receipt rejected');
  a.sync(server.accept);
  check(
    server.total == 3 && server.audit.length == 3,
    'A second person counts',
  );
  print('$passed checks passed');
}
