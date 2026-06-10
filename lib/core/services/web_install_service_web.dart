import 'dart:js_interop';

@JS('scholarPathCanInstallPwa')
external bool _scholarPathCanInstallPwa();

@JS('scholarPathPromptPwa')
external JSPromise<JSBoolean> _scholarPathPromptPwa();

Future<bool> canInstallPwa() async => _scholarPathCanInstallPwa();

Future<bool> promptPwaInstall() async {
  try {
    final result = await _scholarPathPromptPwa().toDart;
    return result.toDart;
  } catch (_) {
    return false;
  }
}
