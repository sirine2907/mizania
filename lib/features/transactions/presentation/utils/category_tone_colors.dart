import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/category.dart';

extension CategoryToneColors on CategoryTone {
  /// Soft background used by chips and the transaction icon.
  Color get tint {
    switch (this) {
      case CategoryTone.coral:
        return AppColors.tintCoral;
      case CategoryTone.sky:
        return AppColors.tintSky;
      case CategoryTone.mint:
        return AppColors.tintMint;
      case CategoryTone.yellow:
        return AppColors.tintYellow;
      case CategoryTone.violet:
        return AppColors.tintViolet;
    }
  }

  /// Strong color, used for the selected chip in Quick add.
  Color get brand {
    switch (this) {
      case CategoryTone.coral:
        return AppColors.coral;
      case CategoryTone.sky:
        return AppColors.sky;
      case CategoryTone.mint:
        return AppColors.mint;
      case CategoryTone.yellow:
        return AppColors.yellow;
      case CategoryTone.violet:
        return AppColors.violet;
    }
  }
}
