import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/navegacion/menu.dart';
import '../../core/red/excepciones.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/dimensiones.dart';
import 'app_acciones_flotantes.dart';
import 'app_buscador.dart';
import 'app_shell.dart';
import 'app_tarjeta_registro.dart' show NumeroFila;
import 'app_tarjeta_dato.dart';
import 'app_vacio.dart';

/// Vista de listado del modulo.
///
/// Es el equivalente movil de `ListPage` en el panel web: el UNICO lugar donde
/// se decide como se arma un listado — buscador, contador, filtros, estados de
/// carga y error, tirar para recargar y el boton de crear. Las pantallas solo
/// dicen que datos hay y como se pinta cada fila.
class AppListaPagina<T> extends StatelessWidget {
  const AppListaPagina({
    super.key,
    required this.titulo,
    required this.ruta,
    required this.estado,
    required this.visibles,
    required this.busqueda,
    required this.onBuscar,
    required this.onRecargar,
    required this.fila,
    required this.iconoVacio,
    required this.singular,
    required this.plural,
    this.pistaBusqueda,
    this.onNuevo,
    this.textoNuevo = 'Nuevo',
    this.acciones = const [],
    this.filtro,
    this.indicadores,
    this.encabezado,
    this.pestanas,
    this.tituloVacio,
    this.detalleVacio,
  });

  final String titulo;

  /// Ruta del menu: de ahi salen el color y el nombre del modulo.
  final String ruta;

  /// Estado de la carga. La lista que trae no se usa para pintar: para eso
  /// esta `visibles`, que ya viene filtrada.
  final AsyncValue<List<T>> estado;
  final List<T> visibles;

  final String busqueda;
  final ValueChanged<String> onBuscar;
  final String? pistaBusqueda;

  final Future<void> Function() onRecargar;

  final Widget Function(BuildContext context, T item) fila;

  final VoidCallback? onNuevo;
  final String textoNuevo;

  /// Las demás acciones de la PANTALLA (importar, descargar la plantilla,
  /// exportar). Con ellas, el botón de crear y estas se juntan en un solo
  /// botón flotante "Acciones". Las de cada fila no van aquí: van en la tarjeta.
  final List<AccionGlobal> acciones;

  /// Controles propios de la pantalla junto al contador, normalmente el icono
  /// de filtros.
  final Widget? filtro;

  /// Tarjetas de indicadores sobre el buscador, de dos en dos. Suben con la
  /// lista al deslizar.
  final List<Widget>? indicadores;

  /// Contenido entre los indicadores y el buscador — por ejemplo un selector
  /// de almacén, cuando cambiar de contexto es más que un filtro más.
  final Widget? encabezado;

  /// Las pestañas de la vista (`AppPestanas`), arriba de todo, como en el panel
  /// web: Productos con sus categorías, marcas y unidades; Cajas con la Bóveda.
  final Widget? pestanas;

  final IconData iconoVacio;
  final String singular;
  final String plural;
  final String? tituloVacio;
  final String? detalleVacio;

  @override
  Widget build(BuildContext context) {
    final grupo = resolverRuta(ruta).grupo;
    final color = grupo?.color ?? Colores.marca;

    // Crear va primero: es la principal.
    final todas = [
      if (onNuevo != null)
        AccionGlobal(
          etiqueta: textoNuevo,
          icono: Icons.add,
          onTap: onNuevo!,
          color: AccionGlobal.verde,
        ),
      ...acciones,
    ];

    return AppShell(
      titulo: titulo,
      subtitulo: grupo?.titulo,
      acentado: color,
      rutaActual: ruta,
      accionFlotante: todas.isEmpty
          ? null
          : AppAccionesFlotantes(acciones: todas, colorUnica: color),
      // Las pestañas quedan fijas arriba; lo demás (indicadores, encabezado como el filtro de fecha, buscador y lista)
      // sube junto al deslizar, para que la lista tenga toda la pantalla y no quede un bloque quieto encima.
      child: Column(
        children: [
          ?pestanas,
          Expanded(
            child: RefreshIndicator(
              onRefresh: onRecargar,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (indicadores != null && indicadores!.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.only(top: Dimen.espacio3),
                      sliver: SliverToBoxAdapter(
                        child: AppFilaDatos(tarjetas: indicadores!),
                      ),
                    ),
                  if (encabezado != null)
                    SliverPadding(
                      padding: const EdgeInsets.only(top: Dimen.espacio3),
                      sliver: SliverToBoxAdapter(child: encabezado!),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(Dimen.espacio4),
                      child: Row(
                        children: [
                          Expanded(
                            child: AppBuscador(
                              valor: busqueda,
                              onCambio: onBuscar,
                              pista: pistaBusqueda ?? 'Buscar',
                            ),
                          ),
                          ?filtro,
                        ],
                      ),
                    ),
                  ),
                  ...estado.when(
                    loading: () => const [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ],
                    error: (e, pila) => [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: AppVacio(
                          icono: Icons.wifi_off_outlined,
                          titulo: 'No se pudo cargar',
                          detalle: e is ApiExcepcion
                              ? e.texto
                              : 'No pudimos cargar ${plural.toLowerCase()}.',
                          accion: FilledButton.icon(
                            onPressed: () => onRecargar(),
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('Reintentar'),
                          ),
                        ),
                      ),
                    ],
                    data: (_) => visibles.isEmpty
                        ? [
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: AppVacio(
                                icono: iconoVacio,
                                titulo: tituloVacio ?? 'Sin $plural',
                                detalle:
                                    detalleVacio ??
                                    (busqueda.isEmpty
                                        ? 'Registra el primero con el botón de abajo.'
                                        : 'Ninguno coincide con lo que buscaste.'),
                              ),
                            ),
                          ]
                        : [
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                Dimen.espacio4,
                                0,
                                Dimen.espacio4,
                                // Hueco al final para que el boton flotante no tape
                                // la ultima fila.
                                Dimen.espacio6 * 2,
                              ),
                              sliver: SliverList.separated(
                                itemCount: visibles.length,
                                separatorBuilder: (context, i) =>
                                    const SizedBox(height: Dimen.espacio2),
                                // El número de la esquina de la tarjeta: el Id del registro,
                                // el mismo de la base de datos (CP-0001 es el 1). Lo pone la
                                // lista para que ninguna pantalla tenga que pasarlo.
                                itemBuilder: (context, i) => NumeroFila(
                                  numero: _idDe(visibles[i]) ?? i + 1,
                                  child: fila(context, visibles[i]),
                                ),
                              ),
                            ),
                          ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// El Id de un registro, si tiene uno: todos los modelos de la app lo llaman
/// `id`. Sin él (una fila armada a mano), la tarjeta numera por posición.
int? _idDe(Object? item) {
  try {
    final id = (item as dynamic).id;
    return id is int ? id : null;
  } on NoSuchMethodError {
    return null;
  }
}
