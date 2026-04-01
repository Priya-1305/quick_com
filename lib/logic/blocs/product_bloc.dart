import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../repositories/product_repository.dart';
import '../../models/product_model.dart';
import 'dart:async';

// EVENTS
abstract class ProductEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchProducts extends ProductEvent {
  final String region;
  FetchProducts(this.region);

  @override
  List<Object?> get props => [region];
}

class ProductsUpdated extends ProductEvent {
  final List<ProductModel> products;
  ProductsUpdated(this.products);

  @override
  List<Object?> get props => [products];
}

// STATES
abstract class ProductState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {}
class ProductLoading extends ProductState {}
class ProductLoaded extends ProductState {
  final List<ProductModel> products;
  ProductLoaded(this.products);

  @override
  List<Object?> get props => [products];
}
class ProductError extends ProductState {
  final String message;
  ProductError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLOC
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository _productRepository;
  StreamSubscription<List<ProductModel>>? _productsSubscription;

  ProductBloc({required ProductRepository productRepository})
      : _productRepository = productRepository,
        super(ProductInitial()) {
    on<FetchProducts>(_onFetchProducts);
    on<ProductsUpdated>(_onProductsUpdated);
  }

  void _onFetchProducts(FetchProducts event, Emitter<ProductState> emit) {
    emit(ProductLoading());
    _productsSubscription?.cancel();
    _productsSubscription = _productRepository.getProductsByRegion(event.region)
        .listen((products) {
          add(ProductsUpdated(products));
        }, onError: (e) {
          // Handle error if needed
        });
  }

  void _onProductsUpdated(ProductsUpdated event, Emitter<ProductState> emit) {
    emit(ProductLoaded(event.products));
  }

  @override
  Future<void> close() {
    _productsSubscription?.cancel();
    return super.close();
  }
}
