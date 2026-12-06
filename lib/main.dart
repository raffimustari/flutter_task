import 'package:flutter/material.dart';
import 'providers/app_state.dart';
import 'screens/main_navigation_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const PustakaPintarApp());
}

class PustakaPintarApp extends StatefulWidget {
  final AppState? initialState;

  const PustakaPintarApp({super.key, this.initialState});

  @override
  State<PustakaPintarApp> createState() => _PustakaPintarAppState();
}

class _PustakaPintarAppState extends State<PustakaPintarApp> {
  late final AppState _appState;
  late final bool _ownsState;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.initialState == null;
    _appState = widget.initialState ?? AppState();
  }

  @override
  void dispose() {
    if (_ownsState) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _appState,
      child: MaterialApp(
        title: 'PustakaPintar - Smart Library',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const MainNavigationScreen(),
      ),
    );
  }
}
