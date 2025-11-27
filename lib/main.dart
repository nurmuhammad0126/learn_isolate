import 'dart:developer';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: IsolateDemoScreen());
  }
}

class IsolateDemoScreen extends StatefulWidget {
  const IsolateDemoScreen({super.key});

  @override
  State<IsolateDemoScreen> createState() => _IsolateDemoScreenState();
}

class _IsolateDemoScreenState extends State<IsolateDemoScreen> {
  bool loading = false;
  String resultText = "Natija shu yerda ko‘rinadi";

  /// 1. Sync – main thread (UI qotadi)
  int heavyCalculationSync() {
    int sum = 0;
    for (int i = 0; i < 200000000; i++) {
      sum += i;
    }
    return sum;
  }

  /// 2. Isolate.spawn
  static void heavyTask(SendPort sendPort) {
    int sum = 0;
    for (int i = 0; i < 200000000; i++) {
      sum += i;
    }
    sendPort.send(sum);
  }

  /// 3. Isolate.run
  static int heavyTaskRun(int _) {
    int sum = 0;
    for (int i = 0; i < 200000000; i++) {
      sum += i;
    }
    return sum;
  }

  /// 4. Compute function
  static int heavyTaskCompute(int n) {
    int sum = 0;
    for (int i = 0; i < n; i++) {
      sum += i;
    }
    return sum;
  }

  Future<void> runSync() async {
    setState(() => loading = true);
    final sum = heavyCalculationSync();
    setState(() {
      resultText = "Sync natija: $sum";
      loading = false;
    });
  }

  Future<void> runSpawn() async {
    setState(() => loading = true);
    final receivePort = ReceivePort();
    await Isolate.spawn(heavyTask, receivePort.sendPort);
    receivePort.listen((data) {
      setState(() {
        resultText = "Spawn natija: $data";
        loading = false;
      });
      receivePort.close();
    });
  }

  Future<void> runIsolateRun() async {
    setState(() => loading = true);
    final sum = await Isolate.run(() => heavyTaskRun(0));
    setState(() {
      resultText = "Isolate.run natija: $sum";
      loading = false;
    });
  }

  Future<void> runCompute() async {
    setState(() => loading = true);
    final sum = await compute(heavyTaskCompute, 200000000);
    setState(() {
      resultText = "Compute natija: $sum";
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading) const CircularProgressIndicator(),
              const SizedBox(height: 30),
              Text(
                resultText,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: loading ? null : runSync,
                child: const Text("Sync (UI qotadi)"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: loading ? null : runSpawn,
                child: const Text("Isolate.spawn (UI qotmaydi)"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: loading ? null : runIsolateRun,
                child: const Text("Isolate.run (UI qotmaydi)"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: loading ? null : runCompute,
                child: const Text("Compute (UI qotmaydi)"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    resultText = "Oddiy button ishladi";
                  });
                  log('Oddiy button bosildi');
                },
                child: const Text("Oddiy button"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
