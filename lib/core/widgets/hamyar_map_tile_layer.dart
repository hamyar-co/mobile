import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// Shared Carto Positron basemap used across the app.
///
/// OSM's public tile endpoint blocks generic clients; Carto's light tiles
/// are free for reasonable app usage when attribution is shown.
class HamyarMapTileLayer extends StatelessWidget {
  const HamyarMapTileLayer({super.key});

  static const urlTemplate =
      'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png';
  static const subdomains = ['a', 'b', 'c', 'd'];
  static const userAgentPackageName = 'ir.hamyar.app';

  @override
  Widget build(BuildContext context) {
    return TileLayer(
      urlTemplate: urlTemplate,
      subdomains: subdomains,
      userAgentPackageName: userAgentPackageName,
      maxNativeZoom: 19,
    );
  }
}

/// Required attribution for OpenStreetMap + CARTO basemap.
class HamyarMapAttribution extends StatelessWidget {
  const HamyarMapAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    return const RichAttributionWidget(
      alignment: AttributionAlignment.bottomLeft,
      attributions: [
        TextSourceAttribution('© OpenStreetMap contributors © CARTO'),
      ],
    );
  }
}
