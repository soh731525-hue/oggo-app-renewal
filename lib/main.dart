import 'package:material_ui/material_ui.dart';

import 'core/app_state.dart';
import 'core/tokens.dart';
import 'screens/barcode_screen.dart';
import 'screens/home_screen.dart';
import 'screens/me/me_screen.dart';
import 'screens/myland/myland_screen.dart';
import 'screens/ogpark/ogpark_screen.dart';
import 'widgets/app_scope.dart';
import 'widgets/tabbar.dart';

void main() => runApp(const OggoApp());

class OggoApp extends StatefulWidget {
  const OggoApp({super.key});

  @override
  State<OggoApp> createState() => _OggoAppState();
}

class _OggoAppState extends State<OggoApp> {
  final _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: '오지고랜드',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: T.bg,
          colorScheme: ColorScheme.fromSeed(
            seedColor: T.navy,
            brightness: Brightness.light,
          ),
          // 한글은 기기 기본 글꼴(Noto Sans CJK)로 렌더된다.
          // 시안과 완전히 맞추려면 Noto Sans KR 을 assets 로 넣는다 — [확인 필요]
          fontFamily: null,
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
        ),
        home: const RootShell(),
      ),
    );
  }
}

/// 탭 5개를 담는 껍데기. 탭마다 스택을 따로 둔다.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  AppTab _tab = AppTab.myland;

  final _navKeys = {
    for (final t in AppTab.values) t: GlobalKey<NavigatorState>(),
  };

  Widget _rootFor(AppTab t) => switch (t) {
        AppTab.home => const HomeScreen(),
        AppTab.myland => const MylandScreen(),
        AppTab.barcode => const BarcodeScreen(),
        AppTab.ogpark => const OgparkScreen(),
        AppTab.me => const MeScreen(),
      };

  void _onTap(AppTab t) {
    if (t == _tab) {
      // 같은 탭을 다시 누르면 그 탭의 첫 화면으로
      _navKeys[t]!.currentState?.popUntil((r) => r.isFirst);
      return;
    }
    setState(() => _tab = t);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final nav = _navKeys[_tab]!.currentState;
        if (nav != null && nav.canPop()) {
          nav.pop();
        } else if (_tab != AppTab.myland) {
          setState(() => _tab = AppTab.myland);
        }
      },
      child: Scaffold(
        backgroundColor: T.bg,
        body: Stack(
          children: [
            for (final t in AppTab.values)
              Offstage(
                offstage: t != _tab,
                child: Navigator(
                  key: _navKeys[t],
                  onGenerateRoute: (settings) => MaterialPageRoute(
                    builder: (_) => _rootFor(t),
                    settings: settings,
                  ),
                ),
              ),
          ],
        ),
        bottomNavigationBar: AppTabBar(current: _tab, onTap: _onTap),
      ),
    );
  }
}
