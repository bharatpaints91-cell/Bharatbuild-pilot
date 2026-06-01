import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../shared/models/site_update.dart';

class TimelineItem extends StatelessWidget {
  final SiteUpdate update;
  const TimelineItem({super.key, required this.update});

  IconData get _icon {
    switch (update.updateType) {
      case 'image':  return Icons.photo_camera;
      case 'voice':  return Icons.mic;
      case 'stage_change': return Icons.flag;
      default:       return Icons.chat_bubble_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Icon(_icon, size: 14, color: Colors.white),
              ),
              SizedBox(width: 8.w),
              Text('Site Update',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp)),
              const Spacer(),
              Text(
                DateFormat('dd MMM, hh:mm a').format(update.createdAt),
                style: TextStyle(color: Colors.grey, fontSize: 11.sp),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          if (update.updateType == 'image' && update.mediaUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: update.mediaUrl!,
                placeholder: (_, __) => Container(
                  height: 200.h,
                  color: Colors.grey[200],
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (_, __, ___) =>
                    const Icon(Icons.broken_image, size: 48, color: Colors.grey),
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          if (update.contentText != null)
            Padding(
              padding: EdgeInsets.only(top: 8.h),
              child: Text(update.contentText!,
                  style: TextStyle(fontSize: 15.sp)),
            ),
          if (update.updateType == 'stage_change')
            Container(
              margin: EdgeInsets.only(top: 8.h),
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.flag, color: Colors.orange, size: 16),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      'Stage updated: ${update.contentText ?? ""}',
                      style: TextStyle(
                          fontSize: 13.sp, color: Colors.orange[900]),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
