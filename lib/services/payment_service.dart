import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class PaymentService {
  late Razorpay _razorpay;
  
  final _onSuccessController = StreamController<PaymentSuccessResponse>.broadcast();
  final _onFailureController = StreamController<PaymentFailureResponse>.broadcast();
  final _onExternalWalletController = StreamController<ExternalWalletResponse>.broadcast();

  Stream<PaymentSuccessResponse> get onSuccess => _onSuccessController.stream;
  Stream<PaymentFailureResponse> get onFailure => _onFailureController.stream;
  Stream<ExternalWalletResponse> get onExternalWallet => _onExternalWalletController.stream;

  PaymentService() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void openCheckout({
    required double amount,
    required String name,
    required String description,
    String? email,
    String? contact,
  }) {
    var options = {
      'key': const String.fromEnvironment('RAZORPAY_KEY', defaultValue: 'rzp_test_YOUR_KEY_HERE'),
      'amount': (amount * 100).toInt(),
      'name': name,
      'description': description,
      'timeout': 300,
      'prefill': {
        'contact': contact ?? '9876543210',
        'email': email ?? 'test@razorpay.com',
      },
      'external': {
        'wallets': ['paytm'],
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error opening Razorpay: $e');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    _onSuccessController.add(response);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    _onFailureController.add(response);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _onExternalWalletController.add(response);
  }

  void dispose() {
    _razorpay.clear();
    _onSuccessController.close();
    _onFailureController.close();
    _onExternalWalletController.close();
  }
}
