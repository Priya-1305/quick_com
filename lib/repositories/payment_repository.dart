import '../services/payment_service.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentRepository {
  final PaymentService _paymentService;

  PaymentRepository({PaymentService? paymentService})
      : _paymentService = paymentService ?? PaymentService();

  Stream<PaymentSuccessResponse> get onSuccess => _paymentService.onSuccess;
  Stream<PaymentFailureResponse> get onFailure => _paymentService.onFailure;
  Stream<ExternalWalletResponse> get onExternalWallet => _paymentService.onExternalWallet;

  void openCheckout({
    required double amount,
    required String name,
    required String description,
    String? email,
    String? contact,
  }) {
    _paymentService.openCheckout(
      amount: amount,
      name: name,
      description: description,
      email: email,
      contact: contact,
    );
  }

  void dispose() => _paymentService.dispose();
}
