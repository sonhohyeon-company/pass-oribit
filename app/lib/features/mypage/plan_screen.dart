import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../domain/entitlement.dart';
import '../../providers.dart';

String _won(int value) {
  final s = value.toString();
  final out = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
    out.write(s[i]);
  }
  return '$out원';
}

/// 이용권 안내. 결제는 아직 연동하지 않았으므로 구매 버튼을 두지 않는다.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entitlement = ref.watch(entitlementProvider);
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('이용권')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
        children: [
          PageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (entitlement.isMvpOpenAccess)
                  const NoticeBox(
                    key: Key('open-access-notice'),
                    tone: PillTone.brand,
                    icon: Icons.lock_open_rounded,
                    message:
                        '지금은 시범 운영 기간이라 구현된 모든 기능을 무료로 쓸 수 있어요. '
                        '결제 기능은 아직 연동하지 않았고, 아래 가격은 예정 안내예요.',
                  ),
                const SectionTitle('무료와 프리미엄'),
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: AppSpace.md,
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpace.sm,
                        ),
                        child: Row(
                          children: [
                            const Expanded(flex: 5, child: SizedBox()),
                            Expanded(
                              flex: 3,
                              child: Text(
                                '무료',
                                textAlign: TextAlign.center,
                                style: context.text.labelMedium,
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                '프리미엄',
                                textAlign: TextAlign.center,
                                style: context.text.labelMedium!.copyWith(
                                  color: c.brand,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (final f in PlanFeature.features) ...[
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpace.md,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      f.name,
                                      style: context.text.bodyMedium,
                                    ),
                                    if (!f.available)
                                      Text(
                                        '준비 중',
                                        style: context.text.labelSmall!
                                            .copyWith(color: c.warning),
                                      ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  f.free,
                                  textAlign: TextAlign.center,
                                  style: context.text.bodySmall,
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  f.premium,
                                  textAlign: TextAlign.center,
                                  style: context.text.bodySmall!.copyWith(
                                    color: c.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SectionTitle('프리미엄 가격 (예정)'),
                for (final offer in PlanOffer.offers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.sm),
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpace.lg),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  offer.name,
                                  style: context.text.titleSmall,
                                ),
                                if (offer.months > 1)
                                  Text(
                                    '월 ${_won(offer.monthlyPriceKrw)} 꼴',
                                    style: context.text.labelSmall,
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            _won(offer.priceKrw),
                            style: context.text.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpace.md),
                Text(
                  '가격과 구성은 정식 출시 전에 바뀔 수 있어요.',
                  style: context.text.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
