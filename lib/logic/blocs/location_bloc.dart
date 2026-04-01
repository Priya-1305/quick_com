import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../repositories/location_repository.dart';

// EVENTS
abstract class LocationEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class DetectLocation extends LocationEvent {}
class SelectCity extends LocationEvent {
  final String city;
  SelectCity(this.city);

  @override
  List<Object?> get props => [city];
}

// STATES
abstract class LocationState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LocationInitial extends LocationState {}
class LocationLoading extends LocationState {}
class LocationLoaded extends LocationState {
  final String city;
  LocationLoaded(this.city);

  @override
  List<Object?> get props => [city];
}
class LocationError extends LocationState {
  final String message;
  LocationError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLOC
class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final LocationRepository _locationRepository;

  LocationBloc({required LocationRepository locationRepository})
      : _locationRepository = locationRepository,
        super(LocationInitial()) {
    on<DetectLocation>(_onDetectLocation);
    on<SelectCity>(_onSelectCity);
  }

  Future<void> _onDetectLocation(DetectLocation event, Emitter<LocationState> emit) async {
    emit(LocationLoading());
    try {
      final city = await _locationRepository.getCurrentCity();
      emit(LocationLoaded(city));
    } catch (e) {
      emit(LocationError(e.toString()));
    }
  }

  void _onSelectCity(SelectCity event, Emitter<LocationState> emit) {
    emit(LocationLoaded(event.city));
  }
}
