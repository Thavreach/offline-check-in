// A single server processes requests serially in this small model.
typedef AttendanceKey = ({String session, String person});
typedef Attempt = ({AttendanceKey key, String point});

class Ledger {
  final _accepted = <AttendanceKey, Attempt>{};
  final _audit = <Attempt>[];

  int get total => _accepted.length;
  List<Attempt> get audit => List.unmodifiable(_audit);

  Attempt accept(Attempt request) {
    // The assembly point does not form part of the attendance key.
    return _accepted.putIfAbsent(request.key, () {
      _audit.add(request);
      return request;
    });
  }
}

class Tablet {
  final _pending = <AttendanceKey, Attempt>{};
  final _confirmed = <AttendanceKey, Attempt>{};

  int get pending => _pending.length;
  Attempt? confirmed(AttendanceKey key) => _confirmed[key];

  void tap(Attempt request) {
    if (!_confirmed.containsKey(request.key)) {
      _pending.putIfAbsent(request.key, () => request);
    }
  }

  void sync(Attempt Function(Attempt) send) {
    for (final request in _pending.values.toList()) {
      // If sending throws, leave this attempt queued for the next retry.
      final receipt = send(request);
      if (receipt.key != request.key) {
        throw StateError('Receipt refers to another person or session');
      }
      _confirmed[request.key] = receipt;
      _pending.remove(request.key);
    }
  }
}
