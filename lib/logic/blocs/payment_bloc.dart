import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../models/product_model.dart';
import '../../repositories/payment_repository.dart';
import 'dart:async';

// EVENTS
abstract class PaymentEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class StartPayment extends PaymentEvent {
  final ProductModel product;
  StartPayment(this.product);

  @override
  List<Object?> get props => [product];
}

class PaymentSuccessEvent extends PaymentEvent {
  final PaymentSuccessResponse response;
  PaymentSuccessEvent(this.response);

  @override
  List<Object?> get props => [response];
}

class PaymentErrorEvent extends PaymentEvent {
  final PaymentFailureResponse response;
  PaymentErrorEvent(this.response);

  @override
  List<Object?> get props => [response];
}

class ExternalWalletEvent extends PaymentEvent {
  final ExternalWalletResponse response;
  ExternalWalletEvent(this.response);

  @override
  List<Object?> get props => [response];
}

// STATES
abstract class PaymentState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PaymentInitial extends PaymentState {}
class PaymentProcessing extends PaymentState {}
class PaymentSuccessState extends PaymentState {
  final String paymentId;
  PaymentSuccessState(this.paymentId);

  @override
  List<Object?> get props => [paymentId];
}
class PaymentFailureState extends PaymentState {
  final String message;
  PaymentFailureState(this.message);

  @override
  List<Object?> get props => [message];
}

// BLOC
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaymentRepository _paymentRepository;
  StreamSubscription? _successSubscription;
  StreamSubscription? _failureSubscription;

  PaymentBloc({required PaymentRepository paymentRepository})
      : _paymentRepository = paymentRepository,
        super(PaymentInitial()) {
    on<StartPayment>(_onStartPayment);
    on<PaymentSuccessEvent>(_onPaymentSuccess);
    on<PaymentErrorEvent>(_onPaymentError);

    _successSubscription = _paymentRepository.onSuccess.listen((response) {
      add(PaymentSuccessEvent(response));
    });

    _failureSubscription = _paymentRepository.onFailure.listen((response) {
      add(PaymentErrorEvent(response));
    });
  }

  void _onStartPayment(StartPayment event, Emitter<PaymentState> emit) {
    emit(PaymentProcessing());
    _paymentRepository.openCheckout(
      amount: event.product.price.toDouble(),
      name: event.product.name,
      description: "Buying ${event.product.name}",
    );
  }

  void _onPaymentSuccess(PaymentSuccessEvent event, Emitter<PaymentState> emit) {
    emit(PaymentSuccessState(event.response.paymentId ?? "Unknown ID"));
  }

  void _onPaymentError(PaymentErrorEvent event, Emitter<PaymentState> emit) {
    emit(PaymentFailureState(event.response.message ?? "Payment Failed"));
  }

  @override
  Future<void> close() {
    _successSubscription?.cancel();
    _failureSubscription?.cancel();
    return super.close();
  }
}
