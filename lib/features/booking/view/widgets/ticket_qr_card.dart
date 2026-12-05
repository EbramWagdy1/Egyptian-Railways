import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter/material.dart';

class TicketQrCard extends StatelessWidget {
  const TicketQrCard({
    super.key,
    required this.ticket,
  });

  final TicketDetailsModel ticket;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        ticket.departureTime,
                        style: AppTextStyle.h2.copyWith(
                          color: AppColors.textOnDark,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          height: 2,
                          color: AppColors.darkCardTrack,
                        ),
                      ),
                      Text(
                        ticket.arrivalTime,
                        style: AppTextStyle.h2.copyWith(
                          color: AppColors.textOnDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ticket.fromStation,
                        style: AppTextStyle.caption.copyWith(
                          color: AppColors.textOnDarkMuted,
                        ),
                      ),
                      Text(
                        ticket.toStation,
                        style: AppTextStyle.caption.copyWith(
                          color: AppColors.textOnDarkMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 16,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: Divider(
                      height: 1,
                      thickness: 1.5,
                      color: AppColors.darkCardTrack,
                    ),
                  ),
                  Positioned(
                    left: -8,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -8,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                width: 156,
                height: 156,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: CustomPaint(
                  painter: _TicketQrPainter(
                    seed: ticket.qrToken.isNotEmpty
                        ? ticket.qrToken
                        : ticket.bookingNumber,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Expanded(
                    child: _BottomDetailColumn(
                      label: AppStrings.train,
                      value: ticket.trainNumber,
                    ),
                  ),
                  Expanded(
                    child: _BottomDetailColumn(
                      label: AppStrings.car,
                      value: ticket.carNumber,
                    ),
                  ),
                  Expanded(
                    child: _BottomDetailColumn(
                      label: AppStrings.seat,
                      value: ticket.seatNumber,
                    ),
                  ),
                  Expanded(
                    child: _BottomDetailColumn(
                      label: AppStrings.platform,
                      value: ticket.platform,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomDetailColumn extends StatelessWidget {
  const _BottomDetailColumn({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyle.caption.copyWith(
            color: AppColors.textOnDarkMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyle.bodyBold.copyWith(
            fontSize: 16,
            color: AppColors.textOnDark,
          ),
        ),
      ],
    );
  }
}

class _TicketQrPainter extends CustomPainter {
  const _TicketQrPainter({required this.seed});

  final String seed;

  static const int _gridSize = 21;

  bool _isInFinder(int r, int c) {
    final topLeft = r < 7 && c < 7;
    final topRight = r < 7 && c >= _gridSize - 7;
    final bottomLeft = r >= _gridSize - 7 && c < 7;
    return topLeft || topRight || bottomLeft;
  }

  bool _isFinderModuleDark(int r, int c) {
    final lr = r >= _gridSize - 7 ? r - (_gridSize - 7) : r;
    final lc = c >= _gridSize - 7 ? c - (_gridSize - 7) : c;
    if (lr == 0 || lr == 6 || lc == 0 || lc == 6) return true;
    if (lr >= 2 && lr <= 4 && lc >= 2 && lc <= 4) return true;
    return false;
  }

  bool _isSeparator(int r, int c) {
    if (r == 7 && c <= 7) return true;
    if (c == 7 && r <= 7) return true;
    if (r == 7 && c >= _gridSize - 8) return true;
    if (c == _gridSize - 8 && r <= 7) return true;
    if (r == _gridSize - 8 && c <= 7) return true;
    if (c == 7 && r >= _gridSize - 8) return true;
    return false;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.ink;
    final cellSize = size.width / _gridSize;
    final seedHash = seed.codeUnits.fold<int>(17, (acc, e) => acc * 31 + e);

    for (int r = 0; r < _gridSize; r++) {
      for (int c = 0; c < _gridSize; c++) {
        bool isDark;
        if (_isInFinder(r, c)) {
          isDark = _isFinderModuleDark(r, c);
        } else if (_isSeparator(r, c)) {
          isDark = false;
        } else {
          final v = (r * 37 + c * 19 + seedHash) % 7;
          isDark = v == 0 || v == 2 || v == 4;
        }

        if (isDark) {
          canvas.drawRect(
            Rect.fromLTWH(
              c * cellSize,
              r * cellSize,
              cellSize + 0.3,
              cellSize + 0.3,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TicketQrPainter oldDelegate) {
    return oldDelegate.seed != seed;
  }
}
