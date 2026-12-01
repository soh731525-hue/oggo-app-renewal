import 'package:flutter/widgets.dart';

import '../core/app_state.dart';

/// 전역 상태를 트리에 내려준다. 화면에서는 AppScope.of(context) 로 읽는다.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 를 트리 위에 두어야 합니다');
    return scope!.notifier!;
  }

  /// 값 변화를 구독하지 않고 한 번만 읽을 때
  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 를 트리 위에 두어야 합니다');
    return scope!.notifier!;
  }
}
