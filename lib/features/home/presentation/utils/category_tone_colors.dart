import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/category.dart';

extension CategoryToneColors on CategoryTone {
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
}
