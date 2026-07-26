import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum StepStatus { completed, active, pending }

class StepItem {
  final String label;
  final String timestamp;
  final StepStatus status;

  const StepItem({
    required this.label,
    required this.timestamp,
    required this.status,
  });
}

class StepProgress extends StatelessWidget {
  final List<StepItem> steps;
  final int currentStep;

  const StepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(steps.length * 2 - 1, (index) {
          if (index.isOdd) {
            final stepIdx = index ~/ 2;
            final a = steps[stepIdx].status;
            final b = steps[stepIdx + 1].status;
            final isGreen = a == StepStatus.completed && b == StepStatus.completed;
            return Container(
              width: 32,
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isGreen ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(1),
              ),
            );
          }
          final stepIdx = index ~/ 2;
          final step = steps[stepIdx];
          final isCompleted = step.status == StepStatus.completed;
          final isActive = step.status == StepStatus.active;
          final isPending = step.status == StepStatus.pending;

          Color circleColor;
          Widget inner;
          if (isCompleted) {
            circleColor = AppColors.primary;
            inner = const Icon(Icons.check, color: Colors.white, size: 14);
          } else if (isActive) {
            circleColor = AppColors.primary;
            inner = const SizedBox();
          } else {
            circleColor = Colors.white;
            inner = const SizedBox();
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: circleColor,
                    shape: BoxShape.circle,
                    border: isPending
                        ? Border.all(color: AppColors.border, width: 2)
                        : null,
                  ),
                  child: Center(child: inner),
                ),
                const SizedBox(height: 4),
                Text(step.label, style: AppTypography.caption),
                Text(step.timestamp, style: AppTypography.caption.copyWith(fontSize: 10)),
              ],
            ),
          );
        }),
      ),
    );
  }
}
