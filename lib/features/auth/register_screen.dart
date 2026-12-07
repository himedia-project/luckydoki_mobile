import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../repositories/auth_repository.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _nickCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();

  bool _emailChecked = false;
  bool _phoneVerified = false;
  bool _submitting = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _nickCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _phoneCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkEmail() async {
    final email = _emailCtrl.text.trim();
    if (!email.contains('@')) {
      _showMsg('올바른 이메일 형식을 입력해주세요.');
      return;
    }
    try {
      final exists = await ref.read(authRepositoryProvider).checkEmail(email);
      if (!mounted) return;
      if (exists) {
        setState(() => _emailChecked = false);
        _showMsg('이미 사용 중인 이메일입니다.');
      } else {
        setState(() => _emailChecked = true);
        _showMsg('사용 가능한 이메일입니다.');
      }
    } catch (e) {
      _showMsg(extractApiError(e));
    }
  }

  Future<void> _sendPhoneCode() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.isEmpty) {
      _showMsg('휴대폰 번호를 입력해주세요.');
      return;
    }
    try {
      await ref.read(authRepositoryProvider).sendPhoneCode(phone);
      _showMsg('인증번호를 발송했습니다.');
    } catch (e) {
      _showMsg(extractApiError(e, '인증번호 발송에 실패했습니다.'));
    }
  }

  Future<void> _verifyPhoneCode() async {
    try {
      await ref
          .read(authRepositoryProvider)
          .verifyPhoneCode(_phoneCtrl.text.trim(), _codeCtrl.text.trim());
      if (!mounted) return;
      setState(() => _phoneVerified = true);
      _showMsg('휴대폰 인증이 완료되었습니다.');
    } catch (e) {
      _showMsg(extractApiError(e, '인증번호가 일치하지 않습니다.'));
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_emailChecked) {
      _showMsg('이메일 중복확인을 진행해주세요.');
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(authRepositoryProvider).join(
            email: _emailCtrl.text.trim(),
            nickName: _nickCtrl.text.trim(),
            password: _passwordCtrl.text,
            phone: _phoneCtrl.text.trim(),
            verificationCode: _codeCtrl.text.trim(),
          );
      if (!mounted) return;
      _showMsg('회원가입이 완료되었습니다. 로그인해주세요!');
      context.pop();
    } catch (e) {
      _showMsg(extractApiError(e, '회원가입에 실패했습니다.'));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showMsg(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('회원가입')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (_) => setState(() => _emailChecked = false),
                    decoration: const InputDecoration(labelText: '이메일'),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? '이메일을 확인해주세요.'
                        : null,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: _checkEmail,
                    child: Text(_emailChecked ? '확인완료' : '중복확인'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nickCtrl,
              decoration: const InputDecoration(labelText: '닉네임'),
              validator: (v) =>
                  (v == null || v.trim().length < 2) ? '2자 이상 입력해주세요.' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: '비밀번호'),
              validator: (v) =>
                  (v == null || v.length < 6) ? '6자 이상 입력해주세요.' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _confirmCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: '비밀번호 확인'),
              validator: (v) =>
                  v != _passwordCtrl.text ? '비밀번호가 일치하지 않습니다.' : null,
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: '휴대폰 번호',
                      hintText: '010-1234-5678',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? '번호를 입력해주세요.' : null,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: _sendPhoneCode,
                    child: const Text('인증발송'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _codeCtrl,
                    decoration: InputDecoration(
                      labelText: '인증번호',
                      suffixIcon: _phoneVerified
                          ? const Icon(Icons.check_circle,
                              color: AppColors.primary)
                          : null,
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? '인증번호를 입력해주세요.'
                        : null,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: _verifyPhoneCode,
                    child: Text(_phoneVerified ? '인증됨' : '인증확인'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: Text(_submitting ? '가입 처리 중...' : '회원가입 완료'),
            ),
          ],
        ),
      ),
    );
  }
}
