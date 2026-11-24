import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../constants/app_assets.dart';

/// Offline-first interactive FlutterMap widget for Kota Batu, Malang & Trawas.
///
/// Renders stylized local vector orchard zones, regional corridors, markers, and
/// polylines without requiring internet access. Users can optionally toggle live
/// OpenStreetMap tiles when connected, with graceful error fallback.
class OfflineAwareMap extends StatefulWidget {
  const OfflineAwareMap({
    super.key,
    required this.initialCenter,
    required this.initialZoom,
    this.markers = const [],
    this.polylines = const [],
    this.offlineLabel = 'Peta Lokal Offline • Batu & Malang',
    this.topLeftOverlay,
  });

  final LatLng initialCenter;
  final double initialZoom;
  final List<Marker> markers;
  final List<Polyline> polylines;
  final String offlineLabel;
  final Widget? topLeftOverlay;

  @override
  State<OfflineAwareMap> createState() => _OfflineAwareMapState();
}

class _OfflineAwareMapState extends State<OfflineAwareMap> {
  bool _useOnlineOsmTiles = false;
  bool _tileLoadFailed = false;

  static final List<Polygon> _batuOrchardZones = [
    Polygon(
      points: const [
        LatLng(-7.895, 112.495),
        LatLng(-7.835, 112.495),
        LatLng(-7.835, 112.565),
        LatLng(-7.895, 112.565),
      ],
      color: AppColors.primaryBright.withValues(alpha: 0.14),
      borderColor: AppColors.primary.withValues(alpha: 0.35),
      borderStrokeWidth: 1.5,
      label: 'Kawasan Kebun Kota Batu',
    ),
    Polygon(
      points: const [
        LatLng(-7.700, 112.555),
        LatLng(-7.645, 112.555),
        LatLng(-7.645, 112.615),
        LatLng(-7.700, 112.615),
      ],
      color: AppColors.accentAmber.withValues(alpha: 0.14),
      borderColor: AppColors.accentBrown.withValues(alpha: 0.3),
      borderStrokeWidth: 1.5,
      label: 'Zona Trawas',
    ),
  ];

  static final List<Polyline> _regionalRoads = [
    Polyline(
      points: const [
        LatLng(-7.977, 112.633), // Malang
        LatLng(-7.905, 112.580),
        LatLng(-7.871, 112.526), // Kota Batu
        LatLng(-7.848, 112.536), // Bumiaji
        LatLng(-7.768, 112.573), // Pacet / Jalur Cangar
        LatLng(-7.661, 112.587), // Trawas
      ],
      color: AppColors.inkMuted.withValues(alpha: 0.35),
      strokeWidth: 2.5,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Offline cartographic texture backdrop (always available without internet)
        Container(
          color: const Color(0xFFEAF3EA),
          child: Opacity(
            opacity: _useOnlineOsmTiles && !_tileLoadFailed ? 0.15 : 0.38,
            child: Image.asset(
              AppAssets.agroMapPreview,
              fit: BoxFit.cover,
            ),
          ),
        ),
        FlutterMap(
          options: MapOptions(
            initialCenter: widget.initialCenter,
            initialZoom: widget.initialZoom,
            backgroundColor: Colors.transparent,
          ),
          children: [
            if (_useOnlineOsmTiles)
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.lika.mobile',
                evictErrorTileStrategy:
                    EvictErrorTileStrategy.notVisibleRespectMargin,
                errorTileCallback: (tile, error, stackTrace) {
                  if (mounted && !_tileLoadFailed) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        setState(() => _tileLoadFailed = true);
                      }
                    });
                  }
                },
              ),
            PolygonLayer(polygons: _batuOrchardZones),
            PolylineLayer(
              polylines: [..._regionalRoads, ...widget.polylines],
            ),
            MarkerLayer(markers: widget.markers),
          ],
        ),

        // Top controls: optional back button + offline/online mode toggle
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.topLeftOverlay != null) ...[
                  widget.topLeftOverlay!,
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.borderHairline),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _useOnlineOsmTiles && !_tileLoadFailed
                                ? LucideIcons.wifi
                                : LucideIcons.mapPin,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _tileLoadFailed
                                  ? 'Offline (Koneksi OSM tidak tersedia)'
                                  : _useOnlineOsmTiles
                                      ? 'Tile OSM Online'
                                      : widget.offlineLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.inkPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _useOnlineOsmTiles = !_useOnlineOsmTiles;
                                _tileLoadFailed = false;
                              });
                            },
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.tileGreenBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                _useOnlineOsmTiles ? 'Offline' : 'OSM',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 10,
                                ),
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
        ),
      ],
    );
  }
}
