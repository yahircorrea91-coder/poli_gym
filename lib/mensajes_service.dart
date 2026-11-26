class MensajeItem {
  final String titulo;
  final String subtitulo;
  final String cuerpo;

  const MensajeItem({
    required this.titulo,
    required this.subtitulo,
    required this.cuerpo,
  });
}

class MensajesService {
  MensajesService._();

  static final mensajes = <MensajeItem>[];
  static bool _bienvenidaMostrada = false;

  static void enviarBienvenidaPrimeraVez({
    required String nombre,
    required String idUsuario,
  }) {
    if (_bienvenidaMostrada) return;
    _bienvenidaMostrada = true;

    mensajes.add(
      MensajeItem(
        titulo: '$nombre , $idUsuario',
        subtitulo: '¡Bienvenido a POLIGYM!',
        cuerpo: 'Iniciaste Sesión, Bienvenido',
      ),
    );
  }

  static void agregarMensaje({
    required String titulo,
    required String subtitulo,
    required String cuerpo,
  }) {
    mensajes.insert(
      0,
      MensajeItem(
        titulo: titulo,
        subtitulo: subtitulo,
        cuerpo: cuerpo,
      ),
    );
  }

  static void eliminarMensaje(int index) {
    if (index >= 0 && index < mensajes.length) {
      mensajes.removeAt(index);
    }
  }

  static void limpiarMensajes() {
    mensajes.clear();
  }
}