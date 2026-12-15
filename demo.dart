import 'check_in.dart';

void main() {
  final ledger = Ledger();
  final first = Tablet();
  final second = Tablet();
  const key = (session: 'practice', person: 'guest-7');

  first.tap((key: key, point: 'A'));
  print('Tablet A offline. Pending: ${first.pending}');
  second.tap((key: key, point: 'C'));
  second.sync(ledger.accept);
  print('Tablet C synced. Count: ${ledger.total}');
  first.sync(ledger.accept);
  print('Tablet A reconnected. Accepted point: ${first.confirmed(key)!.point}');
  print('Count: ${ledger.total}. Audit entries: ${ledger.audit.length}.');
}
