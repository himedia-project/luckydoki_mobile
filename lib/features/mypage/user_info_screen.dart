import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/lucky_image.dart';
import '../../repositories/auth_repository.dart';
import '../auth/auth_provider.dart';

class UserInfoScreen extends ConsumerStatefulWidget {
  const UserInfoScreen({super.key});

  @override
  ConsumerState<UserInfoScreen> createState() => _UserInfoScreenState();
}

class _UserInfoScreenState extends ConsumerState<UserInfoScreen> {
  final _nickCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String? _newImagePath;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = ref.read(authProvider).profile;
    if (p != null) {
      _nickCtrl.text = p.nickName;
      _phoneCtrl.text = p.phone ?? '';
    }
  }

  @override
  void dispose() {
    _nickCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file != null && mounted) {
      setState(() => _newImagePath = file.path);
    }
  }

  Future<void> _save() async {
    if (_nickCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      await ref.read(authRepositoryProvider).updateMyProfile(
            nickName: _nickCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            filePath: _newImagePath,
          );
      await ref.read(authProvider.notifier).refreshProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('회원정보가 수정되었습니다.')),
      );
      context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractApiError(e, '수정에 실패했습니다.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(authProvider).profile;

    return Scaffold(
      appBar: AppBar(title: const Text('프로필 수정')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 46,
                  backgroundColor: AppColors.primaryContainer,
                  child: ClipOval(
                    child: _newImagePath != null
                        ? Image.file(
                            File(_newImagePath!),
                            width: 92,
                            height: 92,
                            fit: BoxFit.cover,
                          )
                        : LuckyImage(
                            fileName: profile?.profileImage,
                            width: 92,
                            height: 92,
                            fallbackIcon: Icons.person_rounded,
                          ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: IconButton.filled(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nickCtrl,
            decoration: const InputDecoration(labelText: '닉네임'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: '전화번호'),
          ),
          const SizedBox(height: 26),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? '저장 중...' : '저장하기'),
          ),
        ],
      ),
    );
  }
}
