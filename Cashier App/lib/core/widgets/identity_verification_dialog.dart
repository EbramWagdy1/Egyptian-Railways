import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';

class PassengerIdentityInfo {
  final String name;
  final String? nationalId;
  final String? passportNumber;
  final String? nationality;
  final String? passengerType;

  const PassengerIdentityInfo({
    required this.name,
    this.nationalId,
    this.passportNumber,
    this.nationality,
    this.passengerType,
  });

  factory PassengerIdentityInfo.fromMap(Map<String, dynamic> map) {
    return PassengerIdentityInfo(
      name: _clean(map['passengerName']) ?? _clean(map['fullName']) ?? '',
      nationalId:
          _clean(map['nationalId']) ?? _clean(map['nationalIdNumber']),
      passportNumber: _clean(map['passportNumber']),
      nationality: _clean(map['nationality']),
      passengerType: _clean(map['passengerType']),
    );
  }

  static String? _clean(dynamic value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    return text;
  }
}

Future<({bool idVerified, bool nameMatches})?> showIdentityVerificationDialog(
  BuildContext context, {
  required List<PassengerIdentityInfo> passengers,
}) {
  return showDialog<({bool idVerified, bool nameMatches})>(
    context: context,
    builder: (_) => _IdentityVerificationDialog(passengers: passengers),
  );
}

class _IdentityVerificationDialog extends StatefulWidget {
  final List<PassengerIdentityInfo> passengers;

  const _IdentityVerificationDialog({required this.passengers});

  @override
  State<_IdentityVerificationDialog> createState() =>
      _IdentityVerificationDialogState();
}

class _IdentityVerificationDialogState
    extends State<_IdentityVerificationDialog> {
  bool _idVerified = false;
  bool _nameMatches = false;

  String _formatNationality(String value) {
    switch (value.toLowerCase()) {
      case 'egypt':
      case 'egyptian':
        return 'مصر';
      default:
        return value;
    }
  }

  bool _isRedundantPassengerType(PassengerIdentityInfo passenger) {
    final nat = passenger.nationality?.toLowerCase();
    final type = passenger.passengerType?.toLowerCase();
    if (nat == null || type == null) return false;
    const egyptValues = {'egypt', 'egyptian', 'مصر', 'مصري'};
    if (egyptValues.contains(nat) && egyptValues.contains(type)) {
      return true;
    }
    return _formatNationality(passenger.nationality!) ==
        _formatPassengerType(passenger.passengerType!);
  }

  String _formatPassengerType(String value) {
    switch (value.toLowerCase()) {
      case 'egyptian':
        return 'مصري';
      case 'foreigner':
        return 'أجنبي';
      case 'adult':
        return 'بالغ';
      case 'child':
        return 'طفل';
      default:
        return value;
    }
  }

  Widget _infoRow(String label, String value, {bool isLtr = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppFonts.subtitle),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              style: AppFonts.bodyBold,
              textDirection: isLtr ? TextDirection.ltr : null,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('تأكيد بيانات الراكب'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final passenger in widget.passengers)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.softBlueBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (passenger.name.isNotEmpty)
                      _infoRow('الاسم', passenger.name),
                    if (passenger.nationalId != null)
                      _infoRow('الرقم القومي', passenger.nationalId!,
                          isLtr: true),
                    if (passenger.passportNumber != null)
                      _infoRow('رقم جواز السفر', passenger.passportNumber!,
                          isLtr: true),
                    if (passenger.nationality != null)
                      _infoRow('الجنسية',
                          _formatNationality(passenger.nationality!)),
                    if (passenger.passengerType != null &&
                        !_isRedundantPassengerType(passenger))
                      _infoRow('نوع الراكب',
                          _formatPassengerType(passenger.passengerType!)),
                    if (passenger.nationalId == null &&
                        passenger.passportNumber == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          'لا يوجد رقم هوية مسجل',
                          style: AppFonts.subtitle
                              .copyWith(color: AppColors.slateGray),
                        ),
                      ),
                  ],
                ),
              ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _idVerified,
              title: const Text('تم فحص مستند إثبات الهوية'),
              onChanged: (value) =>
                  setState(() => _idVerified = value ?? false),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _nameMatches,
              title: const Text('الاسم مطابق للتذكرة'),
              onChanged: (value) =>
                  setState(() => _nameMatches = value ?? false),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _idVerified && _nameMatches
              ? () => Navigator.pop(
                    context,
                    (idVerified: _idVerified, nameMatches: _nameMatches),
                  )
              : null,
          child: const Text('تأكيد'),
        ),
      ],
    );
  }
}
