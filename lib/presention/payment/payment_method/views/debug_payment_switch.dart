import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/di/di.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../payment_data/mock_payment_service.dart';
import '../../payment_data/payment_service.dart';

/// DEBUG ONLY. A switch that makes the next payment fail, so the failure flow
/// can be tried without a payment API. It builds nothing in release and
/// profile builds, and only when the mock payment service is the one in use.
///
/// Its words are not product copy, so they are not translated.
class DebugPaymentSwitch extends StatelessWidget {
  const DebugPaymentSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    final service = getIt<PaymentService>();
    if (service is! MockPaymentService) return const SizedBox.shrink();
    final c = context.tcColors;
    return ValueListenableBuilder<bool>(
      valueListenable: service.failNext,
      builder: (context, failNext, _) => Row(
        spacing: TcSpacing.s12 * context.tcScale,
        children: [
          Expanded(
            child: Text(
              'Debug: fail the next payment',
              style: context.tcText.caption.copyWith(color: c.textSecondary),
            ),
          ),
          TcSwitch(
            value: failNext,
            semanticLabel: 'Debug: fail the next payment',
            onChanged: (value) => service.failNext.value = value,
          ),
        ],
      ),
    );
  }
}
