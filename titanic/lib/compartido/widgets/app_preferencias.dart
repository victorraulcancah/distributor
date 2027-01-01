import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/navegacion/formato_navegacion.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/tema_controlador.dart';

/// Preferencias de este teléfono (tema y cómo se navega), en una hoja que sube desde abajo: se alcanza con el pulgar
/// y el cambio se ve al instante detrás, sin botón de guardar.
Future<void> abrirPreferencias(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    // El fondo lo pinta la hoja misma: así cambia al instante si se elige otro tema con ella abierta.
    backgroundColor: Colors.transparent,
    builder: (_) => const _Preferencias(),
  );
}

class _Preferencias extends ConsumerWidget {
  const _Preferencias();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = ref.watch(modoTemaProvider);
    final formato = ref.watch(formatoNavegacionProvider);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colores.superficie,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colores.lineaFuerte,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colores.cabeceraInicio, Colores.cabeceraFin],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.tune_rounded, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preferencias',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colores.tinta,
                        ),
                      ),
                      Text(
                        'Se guardan en este teléfono',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colores.tintaSuave,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                  color: Colores.tintaSuave,
                  tooltip: 'Cerrar',
                ),
              ],
            ),
            const SizedBox(height: 22),
            const _Titulo('Apariencia'),
            _Segmentos<ModoTema>(
              valor: tema,
              opciones: [
                for (final m in ModoTema.values)
                  (
                    m,
                    m.texto,
                    switch (m) {
                      ModoTema.claro => Icons.light_mode_rounded,
                      ModoTema.oscuro => Icons.dark_mode_rounded,
                      ModoTema.sistema => Icons.phone_android_rounded,
                    },
                  ),
              ],
              onCambio: (m) => ref.read(modoTemaProvider.notifier).cambiar(m),
            ),
            const SizedBox(height: 24),
            const _Titulo('Navegación'),
            Row(
              children: [
                for (final f in FormatoNavegacion.values) ...[
                  if (f != FormatoNavegacion.values.first)
                    const SizedBox(width: 12),
                  Expanded(
                    child: _OpcionNavegacion(
                      formato: f,
                      elegida: f == formato,
                      onTap: () => ref
                          .read(formatoNavegacionProvider.notifier)
                          .cambiar(f),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 10),
      child: Text(
        texto.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
          color: Colores.tintaTenue,
        ),
      ),
    );
  }
}

/// Un control segmentado: la opción elegida se resalta con una cápsula blanca que se desliza sobre el riel gris.
class _Segmentos<T> extends StatelessWidget {
  const _Segmentos({
    required this.valor,
    required this.opciones,
    required this.onCambio,
  });

  final T valor;
  final List<(T, String, IconData)> opciones;
  final ValueChanged<T> onCambio;

  @override
  Widget build(BuildContext context) {
    final indice = opciones.indexWhere((o) => o.$1 == valor);
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colores.fondoSuave,
        borderRadius: BorderRadius.circular(16),
      ),
      child: LayoutBuilder(
        builder: (context, caja) {
          final ancho = caja.maxWidth / opciones.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                left: ancho * indice,
                top: 0,
                bottom: 0,
                width: ancho,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colores.superficie,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A0E3A6E),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              // A todo el alto del riel: si no, el ícono y el texto quedan pegados arriba.
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (v, texto, icono) in opciones)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: v == valor,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => onCambio(v),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  icono,
                                  size: 18,
                                  color: v == valor
                                      ? Colores.cabeceraFin
                                      : Colores.tintaSuave,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    texto,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: v == valor
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: v == valor
                                          ? Colores.tinta
                                          : Colores.tintaSuave,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Cada formato con un teléfono en miniatura que muestra dónde queda el menú: se entiende sin leer.
class _OpcionNavegacion extends StatelessWidget {
  const _OpcionNavegacion({
    required this.formato,
    required this.elegida,
    required this.onTap,
  });

  final FormatoNavegacion formato;
  final bool elegida;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const azul = Colores.cabeceraFin;
    return Semantics(
      button: true,
      selected: elegida,
      label: formato.texto,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
          decoration: BoxDecoration(
            color: elegida ? azul.withValues(alpha: 0.07) : Colores.superficie,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: elegida ? azul : Colores.linea,
              width: elegida ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              _Miniatura(formato: formato, activa: elegida),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: elegida ? azul : Colors.transparent,
                      border: Border.all(
                        color: elegida ? azul : Colores.lineaFuerte,
                        width: 2,
                      ),
                    ),
                    child: elegida
                        ? const Icon(Icons.check, size: 12, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      formato.texto,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: elegida ? FontWeight.w700 : FontWeight.w500,
                        color: elegida ? Colores.tinta : Colores.tintaSuave,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Miniatura extends StatelessWidget {
  const _Miniatura({required this.formato, required this.activa});

  final FormatoNavegacion formato;
  final bool activa;

  @override
  Widget build(BuildContext context) {
    final acento = activa ? Colores.cabeceraFin : Colores.lineaFuerte;
    final relleno = Colores.fondoSuave;
    Widget bloque(double alto) => Container(
      height: alto,
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: relleno,
        borderRadius: BorderRadius.circular(3),
      ),
    );

    return Container(
      width: 58,
      height: 96,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colores.superficie,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colores.lineaFuerte, width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Column(
          children: [
            // La barra azul de arriba, en las dos.
            Container(height: 12, color: acento),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (formato == FormatoNavegacion.lateral)
                    Container(width: 14, color: acento.withValues(alpha: 0.35)),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Column(
                        children: [bloque(10), bloque(10), bloque(10)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (formato == FormatoNavegacion.barra)
              Container(
                height: 12,
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colores.linea)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (var i = 0; i < 4; i++)
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == 0 ? acento : Colores.lineaFuerte,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
