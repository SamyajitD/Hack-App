import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MessageContextMenuWidget extends StatelessWidget {
  final String message;
  final bool isBookmarked;
  final VoidCallback onCopy;
  final VoidCallback onBookmark;
  final VoidCallback onShare;
  final VoidCallback onReport;

  const MessageContextMenuWidget({
    super.key,
    required this.message,
    required this.isBookmarked,
    required this.onCopy,
    required this.onBookmark,
    required this.onShare,
    required this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(3.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildMenuItem(
            icon: 'content_copy',
            title: 'Copy',
            onTap: () {
              Clipboard.setData(ClipboardData(text: message));
              Navigator.pop(context);
              onCopy();
            },
          ),
          _buildMenuItem(
            icon: isBookmarked ? 'bookmark' : 'bookmark_border',
            title: isBookmarked ? 'Remove Bookmark' : 'Bookmark',
            onTap: () {
              Navigator.pop(context);
              onBookmark();
            },
          ),
          _buildMenuItem(
            icon: 'share',
            title: 'Share',
            onTap: () {
              Navigator.pop(context);
              onShare();
            },
          ),
          Divider(
            color: AppTheme.lightTheme.colorScheme.outline,
            height: 1,
            thickness: 0.5,
          ),
          _buildMenuItem(
            icon: 'report',
            title: 'Report Issue',
            onTap: () {
              Navigator.pop(context);
              onReport();
            },
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required String icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: icon,
              color: isDestructive
                  ? AppTheme.lightTheme.colorScheme.error
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 5.w,
            ),
            SizedBox(width: 4.w),
            Text(
              title,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: isDestructive
                    ? AppTheme.lightTheme.colorScheme.error
                    : AppTheme.lightTheme.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
