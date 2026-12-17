import 'package:flutter/material.dart';

import '../models/task.dart';

/// S3: receives a Task through the constructor; "Mark done" pops true.
/// (This is what the `stful` snippet generates for the name DetailScreen.)
class DetailScreen extends StatefulWidget {
  // TODO(Step 6): Add `required this.task` to the constructor:
  //   const DetailScreen({super.key, required this.task});
  const DetailScreen({super.key, required this.task});

  final Task task;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _app = AppLifecycleListener(
    onPause: () => debugPrint('App: paused'),
  );

  @override
  void initState() {
    super.initState();
    debugPrint('Detail: initState');
  }

  @override
  void dispose() {
    _app.dispose();
    debugPrint('Detail: dispose');
    super.dispose();
  }

  void _done() => Navigator.pop(context, true);

  @override
  Widget build(BuildContext context) {
    // TODO(Step 6): final t = widget.task; then return a Scaffold with
    //   appBar: AppBar(title: Text('${t.title} · [ID]')),
    //   body: Center(child: FilledButton(onPressed: _done,
    //       child: const Text('Mark done'))),
      final t = widget.task;
    return Scaffold(
      appBar: AppBar(title: Text('${t.title} · 67125740')),
      body: Center(
        child: FilledButton(
          onPressed: _done,
          child: const Text('Mark done'),
        ),
      ),
    );
  }
}
