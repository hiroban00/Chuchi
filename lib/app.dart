import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/game_controller.dart';
import 'core/theme/app_theme.dart';
import 'screens/game_screen.dart';
import 'services/storage_service.dart';

class ChuchiApp extends StatefulWidget {
  const ChuchiApp({
    super.key,
    required this.storage,
  });

  final StorageService storage;

  @override
  State<ChuchiApp> createState() => _ChuchiAppState();
}

class _ChuchiAppState extends State<ChuchiApp> with WidgetsBindingObserver {
  late final GameController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = GameController(storage: widget.storage);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_controller.saveNow());
    } else if (state == AppLifecycleState.resumed) {
      _controller.syncOnResume();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GameController>.value(
      value: _controller,
      child: MaterialApp(
        title: 'Chuchi',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const GameScreen(),
      ),
    );
  }
}
