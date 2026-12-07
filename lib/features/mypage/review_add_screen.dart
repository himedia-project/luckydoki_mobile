import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../repositories/product_repository.dart';

class ReviewAddScreen extends ConsumerStatefulWidget {
  const ReviewAddScreen({
    super.key,
    required this.productId,
    required this.productName,
  });

  final int productId;
  final String productName;

  @override
  ConsumerState<ReviewAddScreen> createState() => _ReviewAddScreenState();
}

class _ReviewAddScreenState extends ConsumerState<ReviewAddScreen> {
  final _contentCtrl = TextEditingController();
  double _rating = 5.0;
  String? _imagePath;
  bool _submitting = false;

  @override
  void dispose() {
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null && mounted) {
      setState(() => _imagePath = file.path);
    }
  }

  Future<void> _submit() async {
    final content = _contentCtrl.text.trim();
    if (content.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('후기 내용을 3자 이상 입력해주세요.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(productRepositoryProvider).createReview(
            productId: widget.productId,
            rating: _rating,
            content: content,
            imagePath: _imagePath,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('리뷰가 등록되었습니다!')),
      );
      context.pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractApiError(e, '리뷰 등록에 실패했습니다.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('리뷰 작성')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.productName,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 18),
          const Text('별점을 선택해주세요',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (index) {
              final starValue = index + 1.0;
              return IconButton(
                onPressed: () => setState(() => _rating = starValue),
                icon: Icon(
                  starValue <= _rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  size: 36,
                  color: AppColors.star,
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _contentCtrl,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: '후기 내용',
              hintText: '작품에 대한 솔직한 후기를 남겨주세요.',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: const Text('사진 첨부'),
              ),
              if (_imagePath != null) ...[
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(_imagePath!),
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => setState(() => _imagePath = null),
                ),
              ],
            ],
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: Text(_submitting ? '등록 중...' : '리뷰 등록'),
          ),
        ],
      ),
    );
  }
}
