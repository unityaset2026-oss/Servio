import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/errors/repository_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/distance.dart';
import '../../../../shared/domain/location_result.dart';
import '../../../../shared/services/current_location_service.dart';
import '../../domain/category.dart';
import '../../domain/nearby_place.dart';
import '../controllers/catalog_providers.dart';

class ProviderMapScreen extends ConsumerStatefulWidget {
  const ProviderMapScreen({
    super.key,
    this.initialCategoryId,
    this.initialCity,
    this.initialDistrict,
  });

  final String? initialCategoryId;
  final String? initialCity;
  final String? initialDistrict;

  @override
  ConsumerState<ProviderMapScreen> createState() => _ProviderMapScreenState();
}

class _ProviderMapScreenState extends ConsumerState<ProviderMapScreen> {
  static const _fallbackCenter = LatLng(41.0082, 28.9784);
  static const _searchRadiusStepsMeters = [3000, 10000, 25000, 50000];

  final _mapController = MapController();
  LocationResult? _currentLocation;
  NearbyPlace? _selectedPlace;
  Category? _selectedCategory;
  String? _selectedCategoryId;
  List<NearbyPlace> _places = const [];
  bool _locationLoading = true;
  bool _placesLoading = true;
  String? _locationError;
  RepositoryException? _placesError;
  int _searchRequestId = 0;
  int _effectiveSearchRadiusMeters = _searchRadiusStepsMeters.first;
  bool _categorySheetOpen = false;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.initialCategoryId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLocationAndPlaces();
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _loadLocationAndPlaces() async {
    setState(() {
      _locationLoading = true;
      _locationError = null;
    });

    LocationResult? location;
    try {
      location = await ref
          .read(currentLocationServiceProvider)
          .getCurrentLocation();
    } on CurrentLocationException catch (error) {
      _locationError = error.message;
    } catch (error) {
      _locationError = 'Konum alınamadı: $error';
    }

    if (!mounted) return;
    await _resolveInitialCategory();
    if (!mounted) return;

    setState(() {
      _currentLocation = location;
      _locationLoading = false;
    });

    await _searchPlaces();

    if (location != null) {
      _mapController.move(LatLng(location.latitude, location.longitude), 13);
    }
  }

  Future<void> _searchPlaces() async {
    final requestId = ++_searchRequestId;
    final location = _currentLocation;
    if (location == null) {
      setState(() {
        _places = const [];
        _placesLoading = false;
      });
      return;
    }

    setState(() {
      _placesLoading = true;
      _placesError = null;
    });

    try {
      final repository = ref.read(nearbyPlacesRepositoryProvider);
      var places = const <NearbyPlace>[];
      var radiusMeters = _searchRadiusStepsMeters.first;
      RepositoryException? lastError;

      for (final radius in _searchRadiusStepsMeters) {
        radiusMeters = radius;
        try {
          places = await repository.searchNearbyPlaces(
            latitude: location.latitude,
            longitude: location.longitude,
            category: _selectedCategory,
            radiusMeters: radius,
          );
          lastError = null;
        } on RepositoryException catch (error) {
          lastError = error;
          continue;
        }
        if (places.isNotEmpty) break;
      }

      if (!mounted || requestId != _searchRequestId) return;
      if (places.isEmpty && lastError != null) {
        setState(() {
          _placesError = lastError;
          _effectiveSearchRadiusMeters = radiusMeters;
          _placesLoading = false;
        });
        return;
      }

      setState(() {
        _places = _sortByDistance(places);
        _effectiveSearchRadiusMeters = radiusMeters;
        _placesLoading = false;
      });
    } on RepositoryException catch (error) {
      if (!mounted || requestId != _searchRequestId) return;
      setState(() {
        _placesError = error;
        _placesLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(activeCategoriesProvider);
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < 390;
    final overlayPadding = compact ? AppSpacing.md : AppSpacing.lg;
    final center = _currentLocation == null
        ? _fallbackCenter
        : LatLng(_currentLocation!.latitude, _currentLocation!.longitude);

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 12,
              minZoom: 5,
              maxZoom: 18,
              onTap: (_, _) => setState(() => _selectedPlace = null),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.servio.app',
              ),
              if (_currentLocation != null)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: LatLng(
                        _currentLocation!.latitude,
                        _currentLocation!.longitude,
                      ),
                      radius: _effectiveSearchRadiusMeters.toDouble(),
                      useRadiusInMeter: true,
                      color: AppColors.secondary.withValues(alpha: 0.08),
                      borderColor: AppColors.secondary.withValues(alpha: 0.35),
                      borderStrokeWidth: 1.5,
                    ),
                  ],
                ),
              MarkerLayer(markers: _buildMarkers(_places)),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap, CARTO',
                    onTap: () => launchUrl(
                      Uri.parse('https://www.openstreetmap.org/copyright'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            left: overlayPadding,
            right: overlayPadding,
            top: MediaQuery.paddingOf(context).top + overlayPadding,
            child: _MapHeaderControls(
              categories: categories,
              selectedCategoryId: _selectedCategoryId,
              isLoading: _placesLoading || _locationLoading,
              placesCount: _places.length,
              radiusMeters: _effectiveSearchRadiusMeters,
              onCategoriesTap: () =>
                  setState(() => _categorySheetOpen = !_categorySheetOpen),
              onRefresh: _locationLoading ? null : _loadLocationAndPlaces,
            ),
          ),
          Positioned(
            left: overlayPadding,
            top: MediaQuery.paddingOf(context).top + (compact ? 78 : 90),
            child: _MapCategoryRail(
              categories: categories,
              selectedCategoryId: _selectedCategoryId,
              onCategorySelected: _selectCategory,
            ),
          ),
          if (_categorySheetOpen)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _MapCategorySheet(
                categories: categories,
                selectedCategoryId: _selectedCategoryId,
                onClose: () => setState(() => _categorySheetOpen = false),
                onCategorySelected: _selectCategory,
              ),
            ),
          if (_placesError != null)
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: _MapNotice(text: _placesError!.message),
            )
          else if (!_placesLoading && _currentLocation == null)
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: _MapNotice(
                text:
                    _locationError ??
                    'Yakındaki yerleri göstermek için konum izni gerekiyor.',
              ),
            )
          else if (!_placesLoading && _places.isEmpty)
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: _MapNotice(
                text: _selectedCategory == null
                    ? '50 km içinde gösterilecek yer bulunamadı.'
                    : 'Bu kategori için 50 km içinde yer bulunamadı.',
              ),
            )
          else if (_selectedPlace != null)
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: _PlaceMapCard(
                place: _selectedPlace!,
                currentLocation: _currentLocation,
                onDirections: () => _openDirections(_selectedPlace!),
                onOpenOsm: () => _openOsm(_selectedPlace!),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _selectCategory(Category? category) async {
    setState(() {
      _selectedCategory = category;
      _selectedCategoryId = category?.id;
      _selectedPlace = null;
      _placesError = null;
      _categorySheetOpen = false;
      _effectiveSearchRadiusMeters = _searchRadiusStepsMeters.first;
    });
    await _searchPlaces();
  }

  List<Marker> _buildMarkers(List<NearbyPlace> places) {
    final markers = <Marker>[];

    if (_currentLocation != null) {
      markers.add(
        Marker(
          point: LatLng(
            _currentLocation!.latitude,
            _currentLocation!.longitude,
          ),
          width: 42,
          height: 42,
          child: const _CurrentLocationMarker(),
        ),
      );
    }

    for (final place in places) {
      markers.add(
        Marker(
          point: LatLng(place.latitude, place.longitude),
          width: 48,
          height: 48,
          child: GestureDetector(
            onTap: () {
              setState(() => _selectedPlace = place);
              _mapController.move(
                LatLng(place.latitude, place.longitude),
                math.max(_mapController.camera.zoom, 14),
              );
            },
            child: _PlaceMarker(
              place: place,
              isSelected: place.id == _selectedPlace?.id,
            ),
          ),
        ),
      );
    }

    return markers;
  }

  List<NearbyPlace> _sortByDistance(List<NearbyPlace> places) {
    final location = _currentLocation;
    if (location == null) return places;

    return [...places]..sort((a, b) {
      final aKm = haversineKm(
        lat1: location.latitude,
        lon1: location.longitude,
        lat2: a.latitude,
        lon2: a.longitude,
      );
      final bKm = haversineKm(
        lat1: location.latitude,
        lon1: location.longitude,
        lat2: b.latitude,
        lon2: b.longitude,
      );
      return aKm.compareTo(bKm);
    });
  }

  Future<void> _openDirections(NearbyPlace place) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${place.latitude},${place.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openOsm(NearbyPlace place) async {
    final uri = Uri.parse(
      'https://www.openstreetmap.org/${place.osmType}/${place.osmId}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _resolveInitialCategory() async {
    final categoryId = _selectedCategoryId;
    if (_selectedCategory != null || categoryId == null) return;

    try {
      final categories = await ref.read(activeCategoriesProvider.future);
      Category? category;
      for (final item in [...categories, ..._extraMapCategories]) {
        if (item.id == categoryId || item.slug == categoryId) {
          category = item;
          break;
        }
      }
      if (category == null) return;
      _selectedCategory = category;
      _selectedCategoryId = category.id;
    } catch (_) {
      return;
    }
  }
}

const _extraMapCategories = [
  Category(id: 'osm-car-service', name: 'Araç Servis', slug: 'arac-servis'),
];

class _MapUiColors {
  const _MapUiColors._();

  static const dark = AppColors.primary;
  static final darkMuted = AppColors.primary.withValues(alpha: 0.92);
  static const accent = AppColors.secondary;
  static const onAccent = Colors.white;
  static final outline = AppColors.secondary.withValues(alpha: 0.34);
}

class _MapHeaderControls extends StatelessWidget {
  const _MapHeaderControls({
    required this.categories,
    required this.selectedCategoryId,
    required this.isLoading,
    required this.placesCount,
    required this.radiusMeters,
    required this.onCategoriesTap,
    required this.onRefresh,
  });

  final AsyncValue<List<Category>> categories;
  final String? selectedCategoryId;
  final bool isLoading;
  final int placesCount;
  final int radiusMeters;
  final VoidCallback onCategoriesTap;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 390;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MapControlChip(
          icon: Icons.grid_view_rounded,
          label: _selectedLabel(),
          trailingIcon: Icons.keyboard_arrow_down_rounded,
          isActive: selectedCategoryId != null,
          height: compact ? 40 : 44,
          minWidth: compact ? 86 : 96,
          maxWidth: compact ? 140 : 168,
          horizontalPadding: compact ? AppSpacing.sm : AppSpacing.md,
          fontSize: compact ? 13 : 14,
          iconSize: compact ? 18 : 20,
          onTap: onCategoriesTap,
        ),
        const Spacer(),
        _RoundMapButton(
          icon: Icons.my_location_rounded,
          isLoading: isLoading,
          dimension: compact ? 48 : 52,
          onTap: onRefresh,
          tooltip: '$placesCount yer · ${_radiusText()}',
        ),
      ],
    );
  }

  String _selectedLabel() {
    if (selectedCategoryId == null) return 'Tümü';
    final items = _categoryItems(categories);
    for (final item in items) {
      if (item.id == selectedCategoryId) return item.name;
    }
    return 'Kategori';
  }

  String _radiusText() {
    if (radiusMeters < 1000) return '$radiusMeters m';
    return '${(radiusMeters / 1000).round()} km';
  }
}

class _MapCategoryRail extends StatelessWidget {
  const _MapCategoryRail({
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
  });

  final AsyncValue<List<Category>> categories;
  final String? selectedCategoryId;
  final Future<void> Function(Category?) onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final items = _railItems(categories);
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 390;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: compact ? 6 : AppSpacing.xs),
              child: _MapControlChip(
                icon: item.icon,
                label: item.label,
                isActive:
                    item.category?.id == selectedCategoryId ||
                    (item.category == null && selectedCategoryId == null),
                height: compact ? 38 : 42,
                minWidth: compact ? 96 : 108,
                maxWidth: compact ? 140 : 158,
                horizontalPadding: compact ? AppSpacing.sm : AppSpacing.md,
                fontSize: compact ? 13 : 14,
                iconSize: compact ? 18 : 20,
                elevation: 5,
                onTap: () => onCategorySelected(item.category),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _MapCategorySheet extends StatelessWidget {
  const _MapCategorySheet({
    required this.categories,
    required this.selectedCategoryId,
    required this.onClose,
    required this.onCategorySelected,
  });

  final AsyncValue<List<Category>> categories;
  final String? selectedCategoryId;
  final VoidCallback onClose;
  final Future<void> Function(Category?) onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < 390;
    final items = _categoryItems(categories);
    return Material(
      color: _MapUiColors.dark,
      elevation: 12,
      shadowColor: Colors.black54,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            compact ? AppSpacing.md : AppSpacing.lg,
            AppSpacing.sm,
            compact ? AppSpacing.md : AppSpacing.lg,
            math.max(AppSpacing.md, bottomPadding + AppSpacing.sm),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 56,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              SizedBox(height: compact ? AppSpacing.md : AppSpacing.lg),
              Row(
                children: [
                  Icon(
                    Icons.tune_rounded,
                    color: _MapUiColors.accent,
                    size: compact ? 22 : 26,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Kategoriler',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(Icons.close_rounded),
                    color: Colors.white,
                    iconSize: compact ? 22 : 24,
                  ),
                ],
              ),
              SizedBox(height: compact ? AppSpacing.sm : AppSpacing.md),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: size.height * 0.48),
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: compact ? 8 : AppSpacing.sm,
                    runSpacing: compact ? 8 : AppSpacing.sm,
                    children: [
                      _CategoryPill(
                        icon: Icons.grid_view_rounded,
                        label: 'Tümü',
                        isActive: selectedCategoryId == null,
                        compact: compact,
                        onTap: () => onCategorySelected(null),
                      ),
                      ...items.map(
                        (category) => _CategoryPill(
                          icon: _iconForCategory(category),
                          label: category.name,
                          isActive: category.id == selectedCategoryId,
                          compact: compact,
                          onTap: () => onCategorySelected(category),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapControlChip extends StatelessWidget {
  const _MapControlChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailingIcon,
    this.isActive = false,
    this.height = 48,
    this.minWidth = 104,
    this.maxWidth = 180,
    this.horizontalPadding = AppSpacing.md,
    this.fontSize = 15,
    this.iconSize = 22,
    this.elevation = 8,
  });

  final IconData icon;
  final String label;
  final IconData? trailingIcon;
  final bool isActive;
  final double height;
  final double minWidth;
  final double maxWidth;
  final double horizontalPadding;
  final double fontSize;
  final double iconSize;
  final double elevation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isActive ? _MapUiColors.onAccent : Colors.white;
    return Material(
      color: isActive ? _MapUiColors.accent : _MapUiColors.darkMuted,
      elevation: elevation,
      shadowColor: Colors.black38,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Container(
          height: height,
          constraints: BoxConstraints(minWidth: minWidth, maxWidth: maxWidth),
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: isActive ? _MapUiColors.accent : _MapUiColors.outline,
              width: 1.4,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isActive ? _MapUiColors.onAccent : _MapUiColors.accent,
                size: iconSize,
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Icon(trailingIcon, color: foreground, size: iconSize),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundMapButton extends StatelessWidget {
  const _RoundMapButton({
    required this.icon,
    required this.isLoading,
    required this.onTap,
    required this.tooltip,
    this.dimension = 56,
  });

  final IconData icon;
  final bool isLoading;
  final VoidCallback? onTap;
  final String tooltip;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: _MapUiColors.accent,
        elevation: 10,
        shadowColor: Colors.black38,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: dimension,
            child: isLoading
                ? Padding(
                    padding: EdgeInsets.all(dimension * 0.28),
                    child: const CircularProgressIndicator(
                      strokeWidth: 3,
                      color: _MapUiColors.onAccent,
                    ),
                  )
                : Icon(
                    icon,
                    color: _MapUiColors.onAccent,
                    size: dimension * 0.52,
                  ),
          ),
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.compact,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? _MapUiColors.accent : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          height: compact ? 40 : 44,
          constraints: BoxConstraints(
            minWidth: compact ? 88 : 100,
            maxWidth: compact ? 176 : 204,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? AppSpacing.sm : AppSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: isActive ? _MapUiColors.accent : _MapUiColors.outline,
              width: 1.6,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isActive ? _MapUiColors.onAccent : _MapUiColors.accent,
                size: compact ? 18 : 20,
              ),
              SizedBox(width: compact ? 6 : AppSpacing.sm),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isActive ? _MapUiColors.onAccent : Colors.white,
                    fontSize: compact ? 13 : 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailItem {
  const _RailItem({
    required this.icon,
    required this.label,
    required this.category,
  });

  final IconData icon;
  final String label;
  final Category? category;
}

List<Category> _categoryItems(AsyncValue<List<Category>> categories) {
  final items = categories.valueOrNull ?? const <Category>[];
  return [...items, ..._extraMapCategories];
}

List<_RailItem> _railItems(AsyncValue<List<Category>> categories) {
  final items = _categoryItems(categories);
  Category? findByText(String text) {
    final normalized = text.toLowerCase();
    for (final item in items) {
      final haystack = '${item.name} ${item.slug}'.toLowerCase();
      if (haystack.contains(normalized)) return item;
    }
    return null;
  }

  final selected = <_RailItem>[
    const _RailItem(
      icon: Icons.grid_view_rounded,
      label: 'Tümü',
      category: null,
    ),
  ];
  for (final label in const [
    'Araç',
    'Elektrik',
    'Tesisat',
    'Klima',
    'Boyacı',
    'Tadilat',
  ]) {
    final category = findByText(label);
    if (category != null) {
      selected.add(
        _RailItem(
          icon: _iconForCategory(category),
          label: category.name,
          category: category,
        ),
      );
    }
  }

  return selected.take(6).toList();
}

IconData _iconForCategory(Category category) {
  final text = _normalizeCategoryText('${category.name} ${category.slug}');
  if (_hasAny(text, const ['arac_yardim', 'oto_yardim', 'yol_yardim'])) {
    return Icons.car_crash_rounded;
  }
  if (_hasAny(text, const ['arac_muayene', 'oto_muayene', 'muayene'])) {
    return Icons.fact_check_rounded;
  }
  if (_hasAny(text, const ['arac_servis', 'oto_servis', 'oto_tamir'])) {
    return Icons.car_repair_rounded;
  }
  if (_hasAny(text, const ['arac', 'oto', 'otomobil', 'vehicle'])) {
    return Icons.directions_car_rounded;
  }
  if (text.contains('araç') || text.contains('arac') || text.contains('oto')) {
    return Icons.car_repair_rounded;
  }
  if (text.contains('elektrik')) return Icons.electrical_services_rounded;
  if (text.contains('tesisat') || text.contains('su')) {
    return Icons.plumbing_rounded;
  }
  if (text.contains('klima') || text.contains('kombi')) {
    return Icons.ac_unit_rounded;
  }
  if (text.contains('boya')) {
    return Icons.format_paint_rounded;
  }
  if (text.contains('mobilya') || text.contains('marangoz')) {
    return Icons.chair_rounded;
  }
  if (text.contains('çilingir') || text.contains('cilingir')) {
    return Icons.key_rounded;
  }
  if (text.contains('cam')) {
    return Icons.window_rounded;
  }
  if (text.contains('bahçe') || text.contains('bahce')) {
    return Icons.yard_rounded;
  }
  if (text.contains('temiz')) {
    return Icons.local_laundry_service_rounded;
  }
  if (text.contains('nakliye')) {
    return Icons.local_shipping_rounded;
  }
  if (text.contains('bilgisayar')) {
    return Icons.computer_rounded;
  }
  if (text.contains('beyaz')) {
    return Icons.kitchen_rounded;
  }
  return Icons.home_repair_service_rounded;
}

String _normalizeCategoryText(String value) {
  return value
      .trim()
      .toLowerCase()
      .replaceAll('ı', 'i')
      .replaceAll('İ', 'i')
      .replaceAll('ğ', 'g')
      .replaceAll('ü', 'u')
      .replaceAll('ş', 's')
      .replaceAll('ö', 'o')
      .replaceAll('ç', 'c')
      .replaceAll(RegExp(r'\s+'), '_')
      .replaceAll('-', '_');
}

bool _hasAny(String text, List<String> needles) {
  for (final needle in needles) {
    if (text.contains(needle)) return true;
  }
  return false;
}

class _PlaceMarker extends StatelessWidget {
  const _PlaceMarker({required this.place, required this.isSelected});

  final NearbyPlace place;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final style = _PlaceCategoryStyle.fromKey(place.categoryKey);
    return AnimatedScale(
      duration: const Duration(milliseconds: 160),
      scale: isSelected ? 1.16 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: isSelected ? _MapUiColors.accent : style.color,
            width: isSelected ? 4 : 3,
          ),
        ),
        child: Icon(style.icon, color: style.color, size: 25),
      ),
    );
  }
}

class _CurrentLocationMarker extends StatelessWidget {
  const _CurrentLocationMarker();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _MapUiColors.dark,
        shape: BoxShape.circle,
        border: Border.all(color: _MapUiColors.accent, width: 4),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: const Icon(Icons.person_pin_circle_rounded, color: Colors.white),
    );
  }
}

class _PlaceMapCard extends StatelessWidget {
  const _PlaceMapCard({
    required this.place,
    required this.currentLocation,
    required this.onDirections,
    required this.onOpenOsm,
  });

  final NearbyPlace place;
  final LocationResult? currentLocation;
  final VoidCallback onDirections;
  final VoidCallback onOpenOsm;

  @override
  Widget build(BuildContext context) {
    final distance = _distanceText();
    final style = _PlaceCategoryStyle.fromKey(place.categoryKey);
    return Material(
      color: AppColors.surface,
      elevation: 6,
      shadowColor: AppColors.shadow,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: style.color.withValues(alpha: 0.14),
              child: Icon(style.icon, color: style.color),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      place.categoryLabel,
                      place.address,
                      distance,
                    ].whereType<String>().join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            SizedBox(
              width: 72,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: onDirections,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(72, 40),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('Yol'),
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: onOpenOsm,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(72, 36),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('OSM'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _distanceText() {
    final location = currentLocation;
    if (location == null) return null;
    final km = haversineKm(
      lat1: location.latitude,
      lon1: location.longitude,
      lat2: place.latitude,
      lon2: place.longitude,
    );
    return '${km.toStringAsFixed(km < 10 ? 1 : 0)} km';
  }
}

class _PlaceCategoryStyle {
  const _PlaceCategoryStyle({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  static _PlaceCategoryStyle fromKey(String key) {
    switch (key) {
      case 'electrician':
      case 'electronics':
      case 'electronics_repair':
      case 'mobile_phone':
        return const _PlaceCategoryStyle(
          icon: Icons.electrical_services_rounded,
          color: AppColors.warning,
        );
      case 'plumber':
        return _PlaceCategoryStyle(
          icon: Icons.plumbing_rounded,
          color: AppColors.primarySwatch[4],
        );
      case 'hvac':
      case 'heating':
        return const _PlaceCategoryStyle(
          icon: Icons.ac_unit_rounded,
          color: AppColors.tertiary,
        );
      case 'painter':
      case 'paint':
        return _PlaceCategoryStyle(
          icon: Icons.format_paint_rounded,
          color: AppColors.secondarySwatch[5],
        );
      case 'carpenter':
      case 'furniture':
        return _PlaceCategoryStyle(
          icon: Icons.chair_rounded,
          color: AppColors.primarySwatch[5],
        );
      case 'locksmith':
        return _PlaceCategoryStyle(
          icon: Icons.key_rounded,
          color: AppColors.primarySwatch[3],
        );
      case 'glaziery':
      case 'windows':
        return _PlaceCategoryStyle(
          icon: Icons.window_rounded,
          color: AppColors.tertiarySwatch[3],
        );
      case 'builder':
      case 'hardware':
      case 'doityourself':
        return const _PlaceCategoryStyle(
          icon: Icons.construction_rounded,
          color: AppColors.secondary,
        );
      case 'garden_centre':
      case 'florist':
      case 'gardener':
        return const _PlaceCategoryStyle(
          icon: Icons.yard_rounded,
          color: AppColors.tertiary,
        );
      case 'laundry':
      case 'dry_cleaning':
      case 'cleaner':
        return _PlaceCategoryStyle(
          icon: Icons.local_laundry_service_rounded,
          color: AppColors.tertiarySwatch[3],
        );
      case 'vehicle_rental':
      case 'logistics':
      case 'truck':
        return const _PlaceCategoryStyle(
          icon: Icons.local_shipping_rounded,
          color: AppColors.secondary,
        );
      case 'appliance':
        return _PlaceCategoryStyle(
          icon: Icons.kitchen_rounded,
          color: AppColors.primarySwatch[4],
        );
      case 'computer':
      case 'computer_repair':
        return _PlaceCategoryStyle(
          icon: Icons.computer_rounded,
          color: AppColors.tertiarySwatch[4],
        );
      case 'vehicle_inspection':
        return _PlaceCategoryStyle(
          icon: Icons.fact_check_rounded,
          color: AppColors.primarySwatch[4],
        );
      case 'car_repair':
      case 'tyres':
      case 'car_parts':
        return _PlaceCategoryStyle(
          icon: Icons.car_repair_rounded,
          color: AppColors.primarySwatch[4],
        );
      default:
        return const _PlaceCategoryStyle(
          icon: Icons.home_repair_service_rounded,
          color: AppColors.secondary,
        );
    }
  }
}

class _MapNotice extends StatelessWidget {
  const _MapNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: 4,
      shadowColor: AppColors.shadow,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: AppColors.textMuted),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}
