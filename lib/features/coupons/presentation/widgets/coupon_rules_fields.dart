import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/phone_text.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/features/campaigns/presentation/screens/campaigns_screen.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/customer_picker_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Who may use a coupon (the owner's ask, 2026-12-09): every customer, or
/// the one chosen on the customer picker.
class CouponCustomerChoice extends StatelessWidget {
  final PickedCustomer? customer;
  final Color boxColour;
  final ValueChanged<PickedCustomer?> onChanged;

  const CouponCustomerChoice({
    super.key,
    required this.customer,
    required this.boxColour,
    required this.onChanged,
  });

  Future<void> _choose(BuildContext context) async {
    // Or the field typed in last takes the keyboard back on the way back, and
    // the form scrolls the choice out of sight
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await Navigator.of(context).pushNamed(
      AppRoutes.customerPicker,
    );
    if (picked is PickedCustomer) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chosen = customer;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: boxColour,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                chosen == null ? Icons.groups_outlined : Icons.person_outline,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: chosen == null
                    ? Text(l10n.everyCustomer)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            chosen.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          if (chosen.phone.isNotEmpty)
                            Text(phoneText(chosen.phone)),
                        ],
                      ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (chosen == null)
            OutlinedButton.icon(
              onPressed: () => _choose(context),
              icon: const Icon(Icons.person_search_outlined),
              label: Text(l10n.chooseCustomer),
            )
          else
            EqualButtonRow(
              children: [
                OutlinedButton(
                  onPressed: () => _choose(context),
                  child: Text(l10n.changeCustomer),
                ),
                OutlinedButton(
                  onPressed: () => onChanged(null),
                  child: Text(l10n.everyCustomer),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// The campaign a coupon belongs to: none, or the one chosen on the
/// campaigns' picker (every campaign, found by its name).
class CouponCampaignChoice extends StatelessWidget {
  final PickedCampaign? campaign;
  final Color boxColour;
  final ValueChanged<PickedCampaign?> onChanged;

  const CouponCampaignChoice({
    super.key,
    required this.campaign,
    required this.boxColour,
    required this.onChanged,
  });

  Future<void> _choose(BuildContext context) async {
    // Or the field typed in last takes the keyboard back on the way back, and
    // the form scrolls the choice out of sight
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await Navigator.of(context).pushNamed(
      AppRoutes.campaignPicker,
    );
    if (picked is PickedCampaign) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chosen = campaign;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: boxColour,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.campaign_outlined, color: Colors.grey.shade600),
              const SizedBox(width: 8),
              Expanded(
                child: chosen == null
                    ? Text(l10n.noCampaign)
                    : Text(
                        chosen.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (chosen == null)
            OutlinedButton.icon(
              onPressed: () => _choose(context),
              icon: const Icon(Icons.search),
              label: Text(l10n.chooseCampaign),
            )
          else
            EqualButtonRow(
              children: [
                OutlinedButton(
                  onPressed: () => _choose(context),
                  child: Text(l10n.changeCampaign),
                ),
                OutlinedButton(
                  onPressed: () => onChanged(null),
                  child: Text(l10n.noCampaign),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
