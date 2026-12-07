import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/lucky_image.dart';
import '../../models/product_model.dart';
import '../../repositories/community_repository.dart';
import '../../repositories/home_repository.dart';

class CommunityAddScreen extends ConsumerStatefulWidget {
  const CommunityAddScreen({super.key});

  @override
  ConsumerState<CommunityAddScreen> createState() => _CommunityAddScreenState();
}

class _CommunityAddScreenState extends ConsumerState<CommunityAddScreen> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();

  final List<String> _imagePaths = [];
  final List<ProductModel> _taggedProducts = [];
  bool _submitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final files = await ImagePicker().pickMultiImage();
    if (files.isNotEmpty && mounted) {
      setState(() => _imagePaths.addAll(files.map((e) => e.path)));
    }
  }

  Future<void> _pickProducts() async {
    final products = await ref.read(homeRepositoryProvider).getProducts();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, ctrl) => StatefulBuilder(
          builder: (_, setModalState) => ListView.builder(
            controller: ctrl,
            itemCount: products.length,
            itemBuilder: (_, idx) {
              final p = products[idx];
              final selected = _taggedProducts.any((e) => e.id == p.id);
              return CheckboxListTile(
                value: selected,
                activeColor: AppColors.primary,
                secondary: LuckyImage(
                  fileName: p.thumbnail,
                  width: 44,
                  height: 44,
                  borderRadius: BorderRadius.circular(8),
                ),
                title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                onChanged: (v) {
                  setModalState(() {
                    if (v == true) {
                      if (!selected) _taggedProducts.add(p);
                    } else {
                      _taggedProducts.removeWhere((e) => e.id == p.id);
                    }
                  });
                  setState(() {});
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();
    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('제목과 내용을 모두 입력해주세요.')),
      );
      return;
    }

    final tags = _tagsCtrl.text
        .split(RegExp(r'[,#\s]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    setState(() => _submitting = true);
    try {
      await ref.read(communityRepositoryProvider).createCommunity(
            title: title,
            content: content,
            tagStrList: tags,
            productIds: _taggedProducts.map((e) => e.id).toList(),
            filePaths: _imagePaths,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('게시글이 등록되었습니다!')),
      );
      context.pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractApiError(e, '게시글 등록에 실패했습니다.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('커뮤니티 글쓰기')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: '제목'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _contentCtrl,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: '내용',
              hintText: '작품 후기나 이야기를 공유해보세요.',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _tagsCtrl,
            decoration: const InputDecoration(
              labelText: '태그 (쉼표 또는 공백 구분)',
              hintText: '예: 은반지, 데일리룩',
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: _pickImages,
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: Text('사진 추가 (${_imagePaths.length})'),
              ),
              OutlinedButton.icon(
                onPressed: _pickProducts,
                icon: const Icon(Icons.local_offer_outlined, size: 18),
                label: Text('작품 태그 (${_taggedProducts.length})'),
              ),
            ],
          ),
          if (_imagePaths.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 82,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _imagePaths.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) => Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        File(_imagePaths[idx]),
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      right: 2,
                      top: 2,
                      child: GestureDetector(
                        onTap: () => setState(() => _imagePaths.removeAt(idx)),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(2),
                          child: const Icon(Icons.close,
                              size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (_taggedProducts.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _taggedProducts
                  .map(
                    (p) => InputChip(
                      label: Text(p.name, maxLines: 1),
                      onDeleted: () => setState(
                          () => _taggedProducts.removeWhere((e) => e.id == p.id)),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: Text(_submitting ? '등록 중...' : '게시글 등록'),
          ),
        ],
      ),
    );
  }
}
