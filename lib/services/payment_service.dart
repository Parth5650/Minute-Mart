import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../constants/payment_constants.dart';
import 'cart_service.dart';

typedef PaymentSuccessCallback = Future<void> Function();

class PaymentService {
  Razorpay? _razorpay;
  final CartService _cartService;

  PaymentService(this._cartService) {
    if (_isMobilePlatform) {
      _razorpay = Razorpay();
    }
  }

  void dispose() {
    _razorpay?.clear();
  }

  Future<void> startCheckout({
    required BuildContext context,
    required String userId,
    required double amount,
    required PaymentSuccessCallback onSuccess,
  }) async {
    if (!_isMobilePlatform) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payments are supported only on Android/iOS devices.'),
          ),
        );
      }
      return;
    }

    final int amountInPaise = (amount * 100).round();

    final options = {
      'key': PaymentConstants.razorpayKey,
      'amount': amountInPaise,
      'currency': 'INR',
      'name': 'Minute Mart',
      'description': 'Cart payment',
      'prefill': {
        'method': 'upi',
        'upi': {'vpa': PaymentConstants.defaultUpiVpa},
      },
      'method': {
        'upi': true,
        'card': false,
        'netbanking': false,
        'wallet': false,
        'emi': false,
        'paylater': false,
      },
      'config': {
        'display': {
          'blocks': {
            'upi': {
              'name': 'UPI',
              'instruments': [
                {'method': 'upi'}
              ]
            }
          },
          'sequence': ['block.upi'],
          'preferences': {'show_default_blocks': false}
        }
      },
      'theme': {'color': '#2E7D32'},
    };

    void handleSuccess(PaymentSuccessResponse r) async {
      try {
        // Simple success - just complete the payment
        await _cartService.payAndDecrementStock(userId);
        await onSuccess();
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Post-payment error: $e')),
          );
        }
      } finally {
        _razorpay?.clear();
      }
    }

    void handleError(PaymentFailureResponse r) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment failed: ${r.message ?? r.code.toString()}')),
        );
      }
      _razorpay?.clear();
    }

    _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, handleSuccess);
    _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, handleError);

    try {
      _razorpay!.open(options);
    } catch (e) {
      _razorpay?.clear();
      rethrow;
    }
  }

  bool get _isMobilePlatform {
    if (kIsWeb) return false;
    // Using defaultTargetPlatform avoids importing dart:io on web
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }
}


