import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_bloc.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_event.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A campaign's name, words and whether a customer may use only one of its
/// codes: a new one, or [campaign] changed. Saved, it closes; the page says if
/// the server refused.
class CampaignDialog extends StatefulWidget {
  final Campaign? campaign;
  final ValueChanged<CampaignDraft> onSave;

  const CampaignDialog({super.key, this.campaign, required this.onSave});

  /// Opens the dialog over the page whose bloc saves it.
  static void show(BuildContext context, {Campaign? campaign}) {
    final bloc = context.read<CampaignsBloc>();
    showDialog<void>(
      context: context,
      builder: (_) => CampaignDialog(
        campaign: campaign,
        onSave: (draft) => bloc.add(SaveCampaignEvent(draft)),
      ),
    );
  }

  @override
  State<CampaignDialog> createState() => _CampaignDialogState();
}

class _CampaignDialogState extends State<CampaignDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.campaign?.name);
  late final _description = TextEditingController(
    text: widget.campaign?.description,
  );
  late bool _oncePerCustomer = widget.campaign?.oncePerCustomer ?? true;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final description = _description.text.trim();
    widget.onSave(
      CampaignDraft(
        id: widget.campaign?.id,
        name: _name.text.trim(),
        description: description.isEmpty ? null : description,
        oncePerCustomer: _oncePerCustomer,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.campaign == null ? l10n.newCampaign : l10n.editCampaign,
      ),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              maxLength: 100,
              decoration: InputDecoration(
                labelText: l10n.campaignName,
                border: const OutlineInputBorder(),
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? l10n.campaignNameRequired
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              maxLength: 500,
              maxLines: 3,
              decoration: InputDecoration(
                // On one line, a little smaller if need be
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(l10n.descriptionOptional),
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            Semantics(
              identifier: 'campaign.once_per_customer',
              container: true,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.oncePerCustomer),
                subtitle: Text(l10n.oncePerCustomerHint),
                value: _oncePerCustomer,
                onChanged: (value) => setState(() => _oncePerCustomer = value),
              ),
            ),
          ],
        ),
      ),
      actions: [
        EqualButtonRow(
          children: [
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: ThemeColors.brandOrange,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.save),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ],
    );
  }
}
