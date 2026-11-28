import 'package:flutter/material.dart';

/// Pie de página con los datos de contacto de POLI GYM.
/// Guardar en: lib/widgets/footer_contacto.dart
class FooterContacto extends StatelessWidget {
  const FooterContacto({super.key});

  Widget _linea(IconData icono, String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 12, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            '$etiqueta: ',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.black.withValues(alpha: 0.8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _linea(Icons.email_outlined, 'Email', 'poligym@gmail.com'),
          _linea(Icons.phone_outlined, 'Teléfono', '(123) 456-7890'),
          _linea(
            Icons.location_on_outlined,
            'Ubicación',
            'Carretera Vergel #001, 35030, Gómez Palacio, Dgo.',
          ),
        ],
      ),
    );
  }
}
