import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hamyar_map_tile_layer.dart';
import '../../../../core/services/location_service.dart';
import '../../../../l10n/strings.dart';

class MapPickerPage extends StatefulWidget {
  const MapPickerPage({super.key});

  @override
  State<MapPickerPage> createState() => _MapPickerPageState();
}

class _MapPickerPageState extends State<MapPickerPage> {
  final _mapController = MapController();
  final _locationService = LocationService();
  // Urmia coordinates: 37.2808° N, 45.0758° E
  LatLng _center = const LatLng(37.2808, 45.0758);
  LatLng? _currentLocation;
  String _address = 'اورمیه، شهر';
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _loadInitialLocation();
  }

  Future<void> _loadInitialLocation() async {
    await _getCurrentLocation();
  }

  void _confirmLocation() {
    context.pop(_address);
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      final location = await _locationService.getCurrentLocation();
      if (location != null && mounted) {
        setState(() {
          _currentLocation = location;
          if (_locationService.isWithinUrmia(location)) {
            _center = location;
            _address = 'موقعیت فعلی';
          } else {
            // If user is outside Urmia, center on Urmia instead
            _center = _locationService.getUrmiaCenter();
            _address = 'اورمیه، شهر';
          }
        });
        _mapController.move(_center, 15);
      } else if (mounted) {
        // Fallback to Urmia if location cannot be determined
        setState(() {
          _center = _locationService.getUrmiaCenter();
          _address = 'اورمیه، شهر';
        });
      }
    } catch (e) {
      print('Error getting location: $e');
      if (mounted) {
        setState(() {
          _center = _locationService.getUrmiaCenter();
          _address = 'اورمیه، شهر';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 14,
              minZoom: 12,
              maxZoom: 18,
              onMapEvent: (event) {
                if (event is MapEventMoveEnd) {
                  setState(() {
                    _center = event.camera.center;
                    _address = '${_center.latitude.toStringAsFixed(4)}, ${_center.longitude.toStringAsFixed(4)}';
                  });
                }
              },
            ),
            children: [
              const HamyarMapTileLayer(),
              const HamyarMapAttribution(),
              if (_currentLocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _currentLocation!,
                      width: 40,
                      height: 40,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.my_location,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              // OSM tile usage policy requires visible attribution.
              const RichAttributionWidget(
                alignment: AttributionAlignment.bottomLeft,
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),
          // Center marker (crosshair)
          Center(
            child: Icon(
              Icons.location_on,
              color: AppColors.primary,
              size: 48,
            ),
          ),
          // Top AppBar
          Positioned(
            top: MediaQuery.of(context).padding.top,
            left: 0,
            right: 0,
            child: AppBar(
              title: const Text(AppStrings.mapSelectOrigin),
              backgroundColor: Colors.black54,
              elevation: 0,
              foregroundColor: Colors.white,
            ),
          ),
          // Location control buttons
          PositionedDirectional(
            end: 16,
            top: MediaQuery.of(context).padding.top + 80,
            child: Column(
              children: [
                FloatingActionButton(
                  mini: true,
                  heroTag: 'location',
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  onPressed: _isLoadingLocation ? null : _getCurrentLocation,
                  child: _isLoadingLocation
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        )
                      : const Icon(Icons.my_location),
                ),
              ],
            ),
          ),
          // Bottom info sheet
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Spacer(),
                      const Text(
                        AppStrings.mapSelectOrigin,
                        style: AppTypography.heading,
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => context.pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.mapMoveToSelect,
                    style: AppTypography.caption,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 8),
                        Expanded(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(_address, style: AppTypography.body),
                          ),
                        ),
                        const Icon(
                          Icons.circle,
                          color: AppColors.primary,
                          size: 10,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: AppStrings.mapConfirm,
                    onPressed: _confirmLocation,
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
