import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Reconstrói [builder] a cada [interval]; usado por cronômetros e
/// contagens regressivas.
class TickingBuilder extends StatefulWidget {
  const TickingBuilder({
    super.key,
    this.interval = const Duration(seconds: 1),
    required this.builder,
  });

  final Duration interval;
  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  State<TickingBuilder> createState() => _TickingBuilderState();
}

class _TickingBuilderState extends State<TickingBuilder> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.interval, (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, DateTime.now());
}
