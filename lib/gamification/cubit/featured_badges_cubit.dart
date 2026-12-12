import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gamification_repository/gamification_repository.dart';

class FeaturedBadgesState {
  const FeaturedBadgesState({
    required this.viewerId,
    this.badges = const {},
    this.saving = false,
  });

  final String? viewerId;
  final Map<String, GamificationBadgeSummary> badges;
  final bool saving;

  GamificationBadgeSummary? get ownBadge => badges[viewerId];
}

class FeaturedBadgesCubit extends Cubit<FeaturedBadgesState> {
  FeaturedBadgesCubit({
    required String? viewerId,
    required this._lookup,
    required this._save,
    Stream<String?>? viewerChanges,
  }) : super(FeaturedBadgesState(viewerId: viewerId)) {
    _viewerSubscription = viewerChanges?.distinct().listen(_switchViewer);
  }

  static const _batchWindow = Duration(milliseconds: 30);
  static const _cacheAge = Duration(minutes: 2);
  static const _retryDelay = Duration(seconds: 15);
  static const _maxCachedIds = 400;

  final Future<Map<String, GamificationBadgeSummary>> Function(
    Iterable<String>,
  )
  _lookup;
  final Future<GamificationBadgeSummary?> Function(String?) _save;
  final _expires = <String, DateTime>{};
  final _pending = <String>{};
  final _inFlight = <String>{};
  StreamSubscription<String?>? _viewerSubscription;
  Timer? _timer;
  Timer? _expiryTimer;
  var _session = 0;
  var _selectionRevision = 0;

  void _switchViewer(String? viewerId) {
    if (isClosed || state.viewerId == viewerId) return;
    _session++;
    _timer?.cancel();
    _timer = null;
    _expiryTimer?.cancel();
    _expiryTimer = null;
    _pending.clear();
    _inFlight.clear();
    _expires.clear();
    emit(FeaturedBadgesState(viewerId: viewerId));
  }

  void request(String? userId) {
    if (isClosed ||
        state.viewerId == null ||
        userId == null ||
        userId.isEmpty) {
      return;
    }
    final expires = _expires[userId];
    if ((expires?.isAfter(DateTime.now()) ?? false) ||
        _inFlight.contains(userId) ||
        !_pending.add(userId)) {
      return;
    }
    _timer ??= Timer(_batchWindow, () => unawaited(_flush()));
  }

  Future<void> _flush() async {
    _timer = null;
    final ids = _pending.toList(growable: false);
    _pending.clear();
    _inFlight.addAll(ids);
    final session = _session;
    final selectionRevision = _selectionRevision;
    try {
      final result = await _lookup(ids);
      if (isClosed || _session != session) return;
      final expires = DateTime.now().add(_cacheAge);
      final badges = Map.of(state.badges);
      for (final id in ids) {
        if (id == state.viewerId && selectionRevision != _selectionRevision) {
          continue;
        }
        _expires.remove(id);
        _expires[id] = expires;
        if (result[id] case final badge?) {
          badges[id] = badge;
        } else {
          badges.remove(id);
        }
      }
      _publish(badges);
    } on Exception {
      if (!isClosed && _session == session) {
        final retryAt = DateTime.now().add(_retryDelay);
        final badges = Map.of(state.badges);
        for (final id in ids) {
          if (id == state.viewerId && selectionRevision != _selectionRevision) {
            continue;
          }
          _expires[id] = retryAt;
          badges.remove(id);
        }
        _publish(badges);
      }
    } finally {
      if (_session == session) _inFlight.removeAll(ids);
    }
  }

  void _publish(Map<String, GamificationBadgeSummary> badges) {
    while (_expires.length > _maxCachedIds) {
      final oldest = _expires.keys.firstWhere((id) => id != state.viewerId);
      _expires.remove(oldest);
      badges.remove(oldest);
    }
    emit(
      FeaturedBadgesState(
        viewerId: state.viewerId,
        badges: Map.unmodifiable(badges),
        saving: state.saving,
      ),
    );
    _scheduleExpiry(badges);
  }

  void _scheduleExpiry(Map<String, GamificationBadgeSummary> badges) {
    _expiryTimer?.cancel();
    DateTime? next;
    for (final id in badges.keys) {
      if (id == state.viewerId) continue;
      final expires = _expires[id];
      if (expires != null && (next == null || expires.isBefore(next))) {
        next = expires;
      }
    }
    if (next == null) return;
    _expiryTimer = Timer(next.difference(DateTime.now()), () {
      if (isClosed) return;
      final now = DateTime.now();
      _publish(
        Map.of(state.badges)..removeWhere((id, _) {
          return id != state.viewerId && !(_expires[id]?.isAfter(now) ?? false);
        }),
      );
    });
  }

  Future<bool> select(String? badgeId) async {
    final viewerId = state.viewerId;
    if (isClosed || viewerId == null || state.saving) return false;
    final session = _session;
    emit(
      FeaturedBadgesState(
        viewerId: viewerId,
        badges: state.badges,
        saving: true,
      ),
    );
    try {
      final selected = await _save(badgeId);
      if (isClosed || _session != session) return false;
      _selectionRevision++;
      _expires[viewerId] = DateTime.now().add(_cacheAge);
      final badges = Map.of(state.badges);
      if (selected == null) {
        badges.remove(viewerId);
      } else {
        badges[viewerId] = selected;
      }
      emit(
        FeaturedBadgesState(
          viewerId: viewerId,
          badges: Map.unmodifiable(badges),
        ),
      );
      return true;
    } on Exception {
      if (!isClosed && _session == session) {
        emit(FeaturedBadgesState(viewerId: viewerId, badges: state.badges));
      }
      return false;
    }
  }

  @override
  Future<void> close() async {
    _session++;
    _timer?.cancel();
    _expiryTimer?.cancel();
    await _viewerSubscription?.cancel();
    await super.close();
  }
}
