import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Result of a single media selection.
class MediaItem {
  final String path;
  final bool isVideo;
  const MediaItem({required this.path, required this.isVideo});
}

/// Reusable media picker section: camera + gallery + multi-select,
/// preview grid, max [maxItems] (default 5). Returns updates via [onChanged].
class MediaPicker extends StatefulWidget {
  final List<MediaItem> initialItems;
  final int maxItems;
  final ValueChanged<List<MediaItem>> onChanged;

  const MediaPicker({
    super.key,
    this.initialItems = const [],
    this.maxItems = 5,
    required this.onChanged,
  });

  @override
  State<MediaPicker> createState() => _MediaPickerState();
}

class _MediaPickerState extends State<MediaPicker> {
  late List<MediaItem> _items;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _items = List.of(widget.initialItems);
  }

  Future<void> _addFromCamera() async {
    if (_items.length >= widget.maxItems) return;
    setState(() => _isLoading = true);
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (file != null) {
        setState(() => _items.add(MediaItem(path: file.path, isVideo: false)));
        widget.onChanged(_items);
      }
    } catch (e) {
      _showError('خطا در گرفتن عکس: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addFromGallery() async {
    if (_items.length >= widget.maxItems) return;
    setState(() => _isLoading = true);
    try {
      final files = await _picker.pickMultiImage(
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (files.isNotEmpty) {
        final remaining = widget.maxItems - _items.length;
        final accepted = files.take(remaining);
        setState(() {
          _items.addAll(
            accepted.map((f) => MediaItem(path: f.path, isVideo: false)),
          );
        });
        widget.onChanged(_items);
        if (files.length > remaining && mounted) {
          _showError(
              'حداکثر ${widget.maxItems} فایل مجاز است. فقط $remaining فایل اضافه شد.');
        }
      }
    } catch (e) {
      _showError('خطا در انتخاب از گالری: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showSourceSheet() async {
    final source = await showModalBottomSheet<_MediaSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined,
                  color: AppColors.primary),
              title: const Text('گرفتن عکس با دوربین',
                  style: TextStyle(fontFamily: 'Vazirmatn')),
              onTap: () => Navigator.pop(ctx, _MediaSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: AppColors.primary),
              title: const Text('انتخاب از گالری',
                  style: TextStyle(fontFamily: 'Vazirmatn')),
              onTap: () => Navigator.pop(ctx, _MediaSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (source == _MediaSource.camera) {
      await _addFromCamera();
    } else if (source == _MediaSource.gallery) {
      await _addFromGallery();
    }
  }

  void _remove(int index) {
    setState(() => _items.removeAt(index));
    widget.onChanged(_items);
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final canAdd = _items.length < widget.maxItems;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_items.length}/${widget.maxItems}',
              style: AppTypography.caption,
            ),
            Text('تصاویر ضمیمه (اختیاری)', style: AppTypography.title),
          ],
        ),
        const SizedBox(height: 8),
        if (_items.isEmpty)
          GestureDetector(
            onTap: _isLoading ? null : _showSourceSheet,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary, width: 1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  if (_isLoading)
                    const SizedBox(
                      height: 32,
                      width: 32,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    const Icon(Icons.add_a_photo_outlined,
                        color: AppColors.primary, size: 32),
                  const SizedBox(height: 4),
                  Text(
                    'افزودن تصویر',
                    style: AppTypography.link,
                  ),
                  Text(
                    'حداکثر ${widget.maxItems} فایل',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _items.length; i++)
                    _MediaThumb(
                      item: _items[i],
                      onRemove: () => _remove(i),
                    ),
                  if (canAdd)
                    GestureDetector(
                      onTap: _isLoading ? null : _showSourceSheet,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.primary,
                            width: 1.2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _isLoading
                            ? const Center(
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                ),
                              )
                            : const Icon(Icons.add,
                                color: AppColors.primary, size: 28),
                      ),
                    ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

enum _MediaSource { camera, gallery }

class _MediaThumb extends StatelessWidget {
  final MediaItem item;
  final VoidCallback onRemove;

  const _MediaThumb({required this.item, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(item.path),
            width: 72,
            height: 72,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 72,
              height: 72,
              color: AppColors.border,
              child: const Icon(Icons.broken_image, color: Colors.white),
            ),
          ),
        ),
        PositionedDirectional(
          top: -6,
          start: -6,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close,
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
