import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A People Hub portrait wall. Use as `MetroTileFace.content` with an accent
/// background. The transparent squares reveal the tile underneath.
class MetroPeopleMosaic extends StatefulWidget {
  /// Portraits should fill their square and may appear more than once.
  const MetroPeopleMosaic({
    super.key,
    required this.portraits,
    this.interval = const Duration(milliseconds: 1700),
    this.seed = 81,
  });

  /// Contact photos, normally images with BoxFit.cover.
  final List<Widget> portraits;

  /// Rest between individual square turns.
  final Duration interval;

  /// Starting arrangement and sequence of turns.
  final int seed;

  @override
  State<MetroPeopleMosaic> createState() => _MosaicState();
}

class _MosaicState extends State<MetroPeopleMosaic>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  )..addStatusListener(_finish);
  late math.Random _random;
  late List<int> _cells;
  Timer? _timer;
  bool _enabled = false;
  int _active = -1, _next = -1;
  int _visible = 9;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _random = math.Random(widget.seed);
    _active = -1;
    _turn.reset();
    final count = widget.portraits.length;
    final order = List.generate(count, (i) => i)..shuffle(_random);
    var photo = 0;
    _cells = List.generate(
      18,
      (i) => count == 0 || const {1, 6, 10, 14}.contains(i)
          ? -1
          : order[photo++ % count],
    );
    _schedule();
  }

  @override
  void didUpdateWidget(MetroPeopleMosaic oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seed != widget.seed ||
        oldWidget.portraits.length != widget.portraits.length) {
      _reset();
    } else if (oldWidget.interval != widget.interval) {
      _schedule();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _enabled =
        TickerMode.valuesOf(context).enabled &&
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (!_enabled) _turn.reset();
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    if (!_enabled || _turn.isAnimating || widget.portraits.isEmpty) return;
    _timer = Timer(widget.interval, () {
      final cells = _cells.take(_visible);
      final blanks = cells.where((v) => v < 0).length;
      final candidates = [
        for (var i = 0; i < _visible; i++)
          if (i != _active) i,
      ];
      _active = candidates[_random.nextInt(candidates.length)];
      final unused = [
        for (var i = 0; i < widget.portraits.length; i++)
          if (!cells.contains(i)) i,
      ];
      final current = _cells[_active];
      if (current >= 0 &&
          blanks < _visible ~/ 3 &&
          (_random.nextBool() || unused.isEmpty)) {
        _next = -1;
      } else if (unused.isNotEmpty) {
        _next = unused[_random.nextInt(unused.length)];
      } else {
        if (current >= 0) _active = _cells.indexOf(-1);
        if (_active < 0 || _active >= _visible) _active = 0;
        _next = _random.nextInt(widget.portraits.length);
      }
      _turn.forward(from: 0);
    });
  }

  void _finish(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    // A portrait borrowed from the hidden half must not repeat on resize.
    final hidden = _cells.indexOf(_next, _visible);
    if (_next >= 0 && hidden >= 0) _cells[hidden] = _cells[_active];
    _cells[_active] = _next;
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _turn.dispose();
    super.dispose();
  }

  Widget _photo(int index) =>
      index < 0 ? const SizedBox.expand() : widget.portraits[index];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = box.maxWidth > box.maxHeight * 1.5 ? 6 : 3;
      _visible = columns * 3;
      return AnimatedBuilder(
        animation: _turn,
        builder: (context, child) => Stack(
          children: [
            for (var i = 0; i < _visible; i++)
              Positioned(
                left: i % columns * box.maxWidth / columns,
                top: i ~/ columns * box.maxHeight / 3,
                width: box.maxWidth / columns,
                height: box.maxHeight / 3,
                child: ClipRect(
                  child: i == _active && _turn.isAnimating
                      ? _flip(i)
                      : _photo(_cells[i]),
                ),
              ),
          ],
        ),
      );
    },
  );

  Widget _flip(int i) {
    final t = Curves.easeInOut.transform(_turn.value);
    final back = t >= .5;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, .003)
        ..rotateX((t - (back ? 1 : 0)) * math.pi),
      child: _photo(back ? _next : _cells[i]),
    );
  }
}
