import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/network/dio_client.dart';
import '../../repositories/auth_repository.dart';
import '../auth/auth_provider.dart';

class SellerApplyScreen extends ConsumerStatefulWidget {
  const SellerApplyScreen({super.key});

  @override
  ConsumerState<SellerApplyScreen> createState() => _SellerApplyScreenState();
}

class _SellerApplyScreenState extends ConsumerState<SellerApplyScreen> {
  final _introCtrl = TextEditingController();
  String? _imagePath;
  bool _submitting = false;

  @override
  void dispose() {
    _introCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file != null && mounted) {
      setState(() => _imagePath = file.path);
    }
  }

  Future<void> _submit() async {
    final intro = _introCtrl.text.trim();
    if (intro.length < 2 || intro.length > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('소개글은 2자 이상 100자 이하로 입력해주세요.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(authRepositoryProvider).upgradeToSeller(
            introduction: intro,
            imagePath: _imagePath,
          );
      await ref.read(authProvider.notifier).refreshProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('작가 입점 신청이 접수되었습니다!')),
      );
      context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractApiError(e, '입점 신청에 실패했습니다.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('작가(셀러) 입점 신청')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            '나만의 핸드메이드 샵을 오픈해보세요!',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _introCtrl,
            maxLength: 100,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: '작가 / 샵 소개글 (2~100자)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_outlined, size: 18),
                label: const Text('샵 대표 이미지'),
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
              ],
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: Text(_submitting ? '신청 중...' : '입점 신청하기'),
          ),
        ],
      ),
    );
  }
}
