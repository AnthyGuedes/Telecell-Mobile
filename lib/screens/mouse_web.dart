import 'dart:js_interop';

@JS('matchMedia')
external _Consulta _matchMedia(String consulta);

extension type _Consulta(JSObject _) implements JSObject {
  external bool get matches;
}

/// O jeito principal de apontar neste aparelho é preciso, como o do mouse, e
/// não o dedo.
bool get temMouse => _matchMedia('(pointer: fine)').matches;
