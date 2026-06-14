import 'package:flutter/material.dart';
import 'package:toy_depderi/core/widgets/decimal_text_input_formatter.dart';

class CurrencyInputField extends StatelessWidget {
  final TextEditingController amountController;
  final TextEditingController rateController;
  final String selectedCurrency; // 'TMT' or 'USD'
  final ValueChanged<String> onCurrencyChanged;
  final bool showRate;
  final String? amountLabel;
  final String? rateLabel;

  const CurrencyInputField({
    super.key,
    required this.amountController,
    required this.rateController,
    required this.selectedCurrency,
    required this.onCurrencyChanged,
    this.showRate = true,
    this.amountLabel,
    this.rateLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  DecimalTextInputFormatter(decimalRange: 4),
                ],
                decoration: InputDecoration(
                  labelText: amountLabel ?? 'Amount',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Required';
                  final parsed = double.tryParse(value);
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 8),
            DropdownButton<String>(
              value: selectedCurrency,
              items: const [
                DropdownMenuItem(value: 'TMT', child: Text('TMT')),
                DropdownMenuItem(value: 'USD', child: Text('USD')),
              ],
              onChanged: (v) => v != null ? onCurrencyChanged(v) : null,
            ),
          ],
        ),
        if (showRate && selectedCurrency == 'USD') ...[
          const SizedBox(height: 8),
          TextFormField(
            controller: rateController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              DecimalTextInputFormatter(decimalRange: 6),
            ],
            decoration: InputDecoration(
              labelText: rateLabel ?? 'Exchange rate (TMT per USD)',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Required';
              final parsed = double.tryParse(value);
              if (parsed == null || parsed <= 0) return 'Enter a valid rate';
              return null;
            },
          ),
        ],
      ],
    );
  }
}
