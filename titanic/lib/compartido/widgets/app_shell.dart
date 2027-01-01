import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/navegacion/formato_navegacion.dart';
import '../../core/tema/acento.dart';
import '../../core/tema/colores.dart';
import '../../core/tema/dimensiones.dart';
import '../../features/auth/estado/auth_controlador.dart';
import '../../features/perfil/vistas/perfil_pagina.dart';
import '../../features/tms/datos/flota_api.dart';
import 'app_alertas_boton.dart';
import 'app_barra_inferior.dart';
import 'app_drawer.dart';
import 'app_preferencias.dart';

/// Armazon de las pantallas internas: barra superior, menu lateral y contenido.
///
/// Toda pantalla dentro de la sesion se monta aqui, asi el menu y la barra se
/// definen una sola vez y no se repiten en cada vista.
class AppShell extends ConsumerWidget {
  const AppShell({
    super.key,
    required this.titulo,
    required this.rutaActual,
    required this.child,
    this.subtitulo,
    this.acentado,
    this.acciones,
    this.accionFlotante,
  });

  final String titulo;

  /// Modulo al que pertenece la vista, en pequeno sobre el titulo.
  final String? subtitulo;

  /// Color del modulo: tine el subtitulo, como en el panel web.
  final Color? acentado;

  final String rutaActual;
  final Widget child;
  final List<Widget>? acciones;

  /// Boton flotante de la pantalla, normalmente el de crear.
  final Widget? accionFlotante;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(authProvider).usuario;
    final barra =
        ref.watch(formatoNavegacionProvider) == FormatoNavegacion.barra;

    // El acento del modulo baja a TODO lo que cuelga de la pantalla, igual que
    // el `data-sys` del panel web: asi los componentes compartidos se tinen
    // solos y ninguna vista tiene que ir pasandoles el color a mano.
    return Acento(
      color: acentado ?? Colores.marca,
      child: Scaffold(
        // Con la barra de abajo no hay menú lateral: se navega solo desde ella.
        drawer: barra ? null : AppDrawer(rutaActual: rutaActual),
        appBar: AppBar(
          // Azul con las esquinas de abajo redondeadas: el texto y los íconos van en blanco.
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          toolbarHeight: 60,
          flexibleSpace: const SizedBox.expand(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colores.cabeceraInicio, Colores.cabeceraFin],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x330E3A6E),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (subtitulo != null)
                Text(
                  subtitulo!.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          actions: [
            ...?acciones,
            const AppAlertasBoton(),
            // Quien esta conectado va aqui, no en el menu: se ve siempre, sin
            // tener que abrir el drawer. El avatar despliega Ver mi perfil y
            // Cerrar sesión — antes estaban sueltos al fondo del drawer.
            if (usuario != null)
              Padding(
                padding: const EdgeInsets.only(right: Dimen.espacio3),
                child: PopupMenuButton<_AccionUsuario>(
                  tooltip: '${usuario.nombre}\n${usuario.rol}',
                  position: PopupMenuPosition.under,
                  onSelected: (accion) => switch (accion) {
                    _AccionUsuario.perfil => context.go(PerfilPagina.ruta),
                    // Tema y navegación, en su propia hoja.
                    _AccionUsuario.preferencias => abrirPreferencias(context),
                    _AccionUsuario.salir =>
                      ref.read(authProvider.notifier).salir(),
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _AccionUsuario.perfil,
                      child: ListTile(
                        leading: Icon(Icons.person_outline),
                        title: Text('Mi perfil'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: _AccionUsuario.preferencias,
                      child: ListTile(
                        leading: Icon(Icons.tune_rounded),
                        title: Text('Preferencias'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: _AccionUsuario.salir,
                      child: ListTile(
                        leading: Icon(Icons.logout, color: Colores.peligro),
                        title: Text(
                          'Cerrar sesión',
                          style: TextStyle(color: Colores.peligro),
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                  child: _Usuario(
                    nombre: usuario.nombre,
                    rol: usuario.rol,
                    avatar: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.white,
                      backgroundImage: usuario.foto == null
                          ? null
                          : NetworkImage(ArchivoApi.url(usuario.foto!)),
                      child: usuario.foto == null
                          ? Text(
                              usuario.inicial,
                              style: const TextStyle(
                                color: Colores.cabeceraInicio,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: child,
        // Con "Barra inferior": Inicio, Ventas, Pedidos, Stock y «Más» (todas las pantallas como aplicaciones).
        // Con "Menú lateral" se navega solo con el ☰ de arriba.
        bottomNavigationBar: barra
            ? AppBarraInferior(rutaActual: rutaActual)
            : null,
        floatingActionButton: accionFlotante,
      ),
    );
  }
}

enum _AccionUsuario { perfil, preferencias, salir }

/// Quién está conectado, en una cápsula translúcida sobre el azul: nombre y rol junto al avatar. En un teléfono
/// angosto solo queda el avatar, para no quitarle sitio al título.
class _Usuario extends StatelessWidget {
  const _Usuario({
    required this.nombre,
    required this.rol,
    required this.avatar,
  });

  final String nombre;
  final String rol;
  final Widget avatar;

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.sizeOf(context).width >= 360;
    return Container(
      padding: EdgeInsets.fromLTRB(ancho ? 10 : 3, 3, 3, 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ancho) ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 84),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    nombre.split(' ').first,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    rol,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
          ],
          avatar,
        ],
      ),
    );
  }
}
