import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/user_safe_error.dart';

class EmployerStripeBillingService {
  EmployerStripeBillingService({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFunctions _functions;

  Future<Uri> createSubscriptionCheckoutUrl() async {
    final url = await _callUrlFunction(
      functionName: 'createEmployerSubscriptionCheckoutSession',
      fallbackMessage: 'Could not start checkout. Please try again.',
      context: 'employer_stripe_checkout',
    );
    return url;
  }

  Future<Uri> createBillingPortalUrl() async {
    final url = await _callUrlFunction(
      functionName: 'createEmployerBillingPortalSession',
      fallbackMessage: 'Could not open billing portal. Please try again.',
      context: 'employer_stripe_portal',
    );
    return url;
  }

  Future<Uri> _callUrlFunction({
    required String functionName,
    required String fallbackMessage,
    required String context,
  }) async {
    try {
      final callable = _functions.httpsCallable(
        functionName,
        options: HttpsCallableOptions(timeout: const Duration(seconds: 60)),
      );
      final result = await callable.call<Map<String, dynamic>>();
      final data = result.data;
      final checkoutUrl = (data['checkoutUrl'] as String? ?? '').trim();
      final portalUrl = (data['portalUrl'] as String? ?? '').trim();
      final raw = checkoutUrl.isNotEmpty ? checkoutUrl : portalUrl;
      if (raw.isEmpty) {
        throw EmployerStripeBillingException(fallbackMessage);
      }
      return Uri.parse(raw);
    } on FirebaseFunctionsException catch (error, stackTrace) {
      debugPrint('$functionName failed: ${error.code} ${error.message}');
      final message = _mapFunctionsError(error, fallbackMessage);
      userSafeErrorMessage(
        fallbackMessage: message,
        context: context,
        error: error,
        stackTrace: stackTrace,
      );
      throw EmployerStripeBillingException(message);
    } catch (error, stackTrace) {
      userSafeErrorMessage(
        fallbackMessage: fallbackMessage,
        context: context,
        error: error,
        stackTrace: stackTrace,
      );
      throw EmployerStripeBillingException(fallbackMessage);
    }
  }

  String _mapFunctionsError(
    FirebaseFunctionsException error,
    String fallbackMessage,
  ) {
    final code = (error.message ?? '').trim().toUpperCase();
    return switch (code) {
      'STRIPE_NOT_CONFIGURED' =>
        'Billing is not configured yet. Please try again later.',
      'BILLING_CUSTOMER_MISSING' =>
        'Subscribe first to manage billing.',
      'EMPLOYER_ROLE_REQUIRED' =>
        'Only employer accounts can manage subscriptions.',
      'AUTH_REQUIRED' => 'Sign in to manage billing.',
      _ => fallbackMessage,
    };
  }
}

class EmployerStripeBillingException implements Exception {
  EmployerStripeBillingException(this.message);
  final String message;
}
