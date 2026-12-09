import 'dart:async';
import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';

enum ItemKind { trash, friend }
enum GameStatus { idle, playing, finished }

class GameItem {
  final int id;
  final String emoji;
  final ItemKind kind;
  double x; // 0..1
  double y; // 0..1
  final double speed;
  final double phase;
  final double floorY; // مكان استقرار القمامة على الرمل
  final int dir; // اتجاه سباحة الكائنات

  GameItem({
    required this.id,
    required this.emoji,
    required this.kind,
    required this.x,
    required this.y,
    required this.speed,
    required this.phase,
    this.floorY = 0,
    this.dir = 1,
  });

  bool get resting => kind == ItemKind.trash && y >= floorY;
}

class TrashGameState {
  final GameStatus status;
  final List<GameItem> items;
  final int score, timeLeft, collected, mistakes, best;
  final String? flash;

  const TrashGameState({
    this.status = GameStatus.idle,
    this.items = const [],
    this.score = 0,
    this.timeLeft = 60,
    this.collected = 0,
    this.mistakes = 0,
    this.best = 0,
    this.flash,
  });

  TrashGameState copyWith({
    GameStatus? status,
    List<GameItem>? items,
    int? score,
    int? timeLeft,
    int? collected,
    int? mistakes,
    int? best,
    String? flash,
    bool clearFlash = false,
  }) =>
      TrashGameState(
        status: status ?? this.status,
        items: items ?? this.items,
        score: score ?? this.score,
        timeLeft: timeLeft ?? this.timeLeft,
        collected: collected ?? this.collected,
        mistakes: mistakes ?? this.mistakes,
        best: best ?? this.best,
        flash: clearFlash ? null : (flash ?? this.flash),
      );

  int get trashCount => items.where((e) => e.kind == ItemKind.trash).length;
  int get stars => score >= 200 ? 3 : score >= 110 ? 2 : score >= 40 ? 1 : 0;
}

class TrashGameCubit extends Cubit<TrashGameState> {
  TrashGameCubit() : super(const TrashGameState());

  static const _trash = ['🥤', '🍾', '🛍️', '🥫', '🧴', '🥡', '🎣'];
  static const _friends = ['🐢', '🐠', '🐙', '🐡', '🦑'];
  static const _dt = 0.033;

  final _rnd = Random();
  Timer? _tick, _clock;
  int _nextId = 0;
  double _spawnAcc = 0;

  void start() {
    _stop();
    _nextId = 0;
    _spawnAcc = 0;
    emit(TrashGameState(
      status: GameStatus.playing,
      best: state.best,
      items: <GameItem>[],
    ));
    _tick = Timer.periodic(const Duration(milliseconds: 33), (_) => _update());
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      final t = state.timeLeft - 1;
      t <= 0 ? _finish() : emit(state.copyWith(timeLeft: t));
    });
  }

  void _update() {
    if (state.status != GameStatus.playing) return;
    final level = 1 + state.score ~/ 60;
    _spawnAcc += _dt;
    final interval = max(0.5, 1.1 - level * 0.1);
    final items = List<GameItem>.of(state.items);

    if (_spawnAcc >= interval) {
      _spawnAcc = 0;
      final it = _spawn(level, items);
      if (it != null) items.add(it);
    }

    for (final it in items) {
      if (it.kind == ItemKind.trash) {
        if (it.y < it.floorY) it.y = min(it.floorY, it.y + it.speed * _dt);
      } else {
        it.x += it.dir * it.speed * _dt;
      }
    }
    items.removeWhere(
        (it) => it.kind == ItemKind.friend && (it.x < -0.2 || it.x > 1.2));
    emit(state.copyWith(items: items));
  }

  GameItem? _spawn(int level, List<GameItem> items) {
    if (_rnd.nextDouble() < 0.2) {
      final dir = _rnd.nextBool() ? 1 : -1;
      return GameItem(
        id: _nextId++,
        emoji: _friends[_rnd.nextInt(_friends.length)],
        kind: ItemKind.friend,
        x: dir > 0 ? -0.1 : 1.1,
        y: 0.12 + _rnd.nextDouble() * 0.5,
        speed: 0.10 + _rnd.nextDouble() * 0.06,
        phase: _rnd.nextDouble() * 6.28,
        dir: dir,
      );
    }
    final trashCount = items.where((e) => e.kind == ItemKind.trash).length;
    if (trashCount >= 14) return null;
    return GameItem(
      id: _nextId++,
      emoji: _trash[_rnd.nextInt(_trash.length)],
      kind: ItemKind.trash,
      x: 0.08 + _rnd.nextDouble() * 0.84,
      y: -0.08,
      speed: 0.06 + _rnd.nextDouble() * 0.05 + level * 0.01,
      phase: _rnd.nextDouble() * 6.28,
      floorY: 0.84 + _rnd.nextDouble() * 0.10,
    );
  }

  void tapItem(int id) {
    if (state.status != GameStatus.playing) return;
    final idx = state.items.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final it = state.items[idx];
    final items = List<GameItem>.of(state.items)..removeAt(idx);

    if (it.kind == ItemKind.trash) {
      emit(state.copyWith(
        items: items,
        score: state.score + 10,
        collected: state.collected + 1,
        flash: '+10 ✨',
      ));
    } else {
      emit(state.copyWith(
        items: items,
        score: max(0, state.score - 5),
        mistakes: state.mistakes + 1,
        flash: '-5 💔',
      ));
    }
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!isClosed) emit(state.copyWith(clearFlash: true));
    });
  }

  void _finish() {
    _stop();
    emit(state.copyWith(
      status: GameStatus.finished,
      timeLeft: 0,
      best: max(state.best, state.score),
    ));
  }

  void _stop() {
    _tick?.cancel();
    _clock?.cancel();
  }

  @override
  Future<void> close() {
    _stop();
    return super.close();
  }
}