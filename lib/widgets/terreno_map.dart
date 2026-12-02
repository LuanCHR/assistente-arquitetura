import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Mapa OpenStreetMap com um marcador (usado em Terrenos e no detalhe do terreno).
class MapaTerreno extends StatelessWidget {
  final MapController? controller;
  final LatLng centro;
  final double zoom;
  final LatLng? marcador;
  final void Function(LatLng)? onTap;
  final bool interativo;

  const MapaTerreno({
    super.key,
    this.controller,
    required this.centro,
    required this.zoom,
    this.marcador,
    this.onTap,
    this.interativo = true,
  });

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: centro,
        initialZoom: zoom,
        onTap: onTap == null ? null : (tapPosition, point) => onTap!(point),
        interactionOptions: InteractionOptions(
          flags: interativo ? InteractiveFlag.all : InteractiveFlag.none,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'br.edu.uscs.arq_assistente',
        ),
        if (marcador != null)
          MarkerLayer(markers: [
            Marker(
              point: marcador!,
              width: 40,
              height: 40,
              alignment: Alignment.topCenter,
              child: const Icon(Icons.location_on, color: Colors.red, size: 40),
            ),
          ]),
        RichAttributionWidget(attributions: [
          TextSourceAttribution('© colaboradores do OpenStreetMap'),
        ]),
      ],
    );
  }
}
