import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/poi_service.dart';
import '../../services/auth_service.dart';
import '../../services/mock_data.dart';
import 'poi_event.dart';
import 'poi_state.dart';

class PoiBloc extends Bloc<PoiEvent, PoiState> {
  final PoiService poiService;
  final AuthService authService;

  PoiBloc({
    required this.poiService,
    required this.authService,
  }) : super(PoiInitial()) {
    on<PoiLoadRequested>(_onLoadRequested);
    on<PoiFilterByCategory>(_onFilterByCategory);
    on<PoiInteractionRecorded>(_onInteractionRecorded);
    on<PoiRefreshRequested>(_onRefreshRequested);
  }

  Future<void> _onLoadRequested(
    PoiLoadRequested event,
    Emitter<PoiState> emit,
  ) async {
    emit(PoiLoading());

    try {
      final pois = await poiService.getNearbyPois(
        latitude: event.latitude,
        longitude: event.longitude,
        user: event.user,
      );

      emit(PoiLoaded(
        pois: pois,
        filteredPois: pois,
        latitude: event.latitude,
        longitude: event.longitude,
        user: event.user,
      ));
    } catch (e) {
      emit(PoiError('خطا در بارگذاری مکان‌ها: ${e.toString()}'));
    }
  }

  Future<void> _onFilterByCategory(
    PoiFilterByCategory event,
    Emitter<PoiState> emit,
  ) async {
    if (state is! PoiLoaded) return;

    final currentState = state as PoiLoaded;

    if (event.category == null) {
      // Show all POIs
      emit(currentState.copyWith(
        filteredPois: currentState.pois,
        clearCategory: true,
      ));
    } else {
      // Filter by category name (String)
      final filtered = currentState.pois
          .where((poi) => poi.category.name == event.category)
          .toList();

      // Find the PoiCategory enum from the name
      final categoryEnum = filtered.isNotEmpty ? filtered.first.category : null;

      emit(currentState.copyWith(
        filteredPois: filtered,
        selectedCategory: categoryEnum,
      ));
    }
  }

  Future<void> _onInteractionRecorded(
    PoiInteractionRecorded event,
    Emitter<PoiState> emit,
  ) async {
    if (state is! PoiLoaded) return;

    final currentState = state as PoiLoaded;
    if (currentState.user == null) return;

    // Find the POI
    final poi = MockData.getPoiById(event.poiId);
    if (poi == null) return;

    // Update user interactions
    final updatedUser =
        currentState.user!.incrementCategoryInteraction(poi.category);

    // Save to backend (mock)
    await authService.updateUserInteractions(
      updatedUser.phoneNumber,
      updatedUser.categoryInteractions,
    );

    // Reload POIs with updated personalization
    final pois = await poiService.getNearbyPois(
      latitude: currentState.latitude,
      longitude: currentState.longitude,
      user: updatedUser,
    );

    // Re-apply current filter if any
    final filteredPois = currentState.selectedCategory != null
        ? pois.where((p) => p.category == currentState.selectedCategory).toList()
        : pois;

    emit(currentState.copyWith(
      pois: pois,
      filteredPois: filteredPois,
      user: updatedUser,
    ));
  }

  Future<void> _onRefreshRequested(
    PoiRefreshRequested event,
    Emitter<PoiState> emit,
  ) async {
    if (state is! PoiLoaded) return;

    final currentState = state as PoiLoaded;

    add(PoiLoadRequested(
      latitude: currentState.latitude,
      longitude: currentState.longitude,
      user: currentState.user,
    ));
  }
}
