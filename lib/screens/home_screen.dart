import 'package:flutter/material.dart';

import '../models/task.dart';

import 'add_screen.dart';

import 'detail_screen.dart';

/// S1: the start screen and the hub of the navigation map.
/// (This is what the `stful` snippet generates for the name HomeScreen.)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _tasks = [Task('Read T4 notes')];

  Future<void> _openAdd() async {
    final task = await Navigator.push(
      context,
      MaterialPageRoute<Task>(builder: (_) => const AddScreen()),
    );
    if (!mounted || task == null) return;
    setState(() => _tasks.add(task));
  }
  Future<void> _openDetail(Task t) async {
    final done = await Navigator.push(
      context,
      MaterialPageRoute<bool>(builder: (_) => DetailScreen(task: t)),
    );
    if (!mounted || done != true) return;
    setState(() => t.done = true);
  }

  @override
  Widget build(BuildContext context) {
    // TODO(Step 3): Return a Scaffold with
    //   appBar: AppBar(title: const Text('Lab L4 · [ID]')),  // your student ID
    //   body: ListView(children: [
    //     for (final t in _tasks) ListTile(title: Text(t.title)),
    //   ]),
    // TODO(Step 5): Add to the Scaffold a floatingActionButton:
    //   FloatingActionButton(onPressed: _openAdd,
    //       child: const Icon(Icons.add)),
    // TODO(Step 7): Replace the ListTile with one that also has
    //   subtitle: Text(t.status) and onTap: () => _openDetail(t).
    return Scaffold(
      appBar: AppBar(title: const Text('Lab L4 · 67125740')),
      body: ListView(
        children: [          for (final t in _tasks)
            ListTile(
              title: Text(t.title),
              subtitle: Text(t.status),
              onTap: () => _openDetail(t),
            ),],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAdd,
        child: const Icon(Icons.add),
      ),
    );
  }
}
