import 'package:flutter/material.dart';

import '../models/service_type.dart';
import '../theme/app_colors.dart';
import '../theme/app_dims.dart';

/// Home screen 2x2 tile: rounded photo, icon badge top-left, title + subtitle.
class ServiceTile extends StatelessWidget {
  const ServiceTile({super.key, required this.service, this.onTap});

  final ServiceType service;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDims.card),
          border: Border.all(color: AppColors.borderSoft),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppDims.photo),
                  child: AspectRatio(
                    aspectRatio: 1.55,
                    child: Image.asset(
                      service.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.primaryContainer,
                        child: Icon(service.icon, size: 40, color: service.iconTint),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 6)],
                    ),
                    child: Icon(service.icon, size: 19, color: service.iconTint),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDims.md),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(service.label, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(service.subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
