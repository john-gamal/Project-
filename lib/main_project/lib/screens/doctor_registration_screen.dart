import '../core/screen_state_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import '../data/auth_cubit.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import 'package:path/path.dart' as path;

class DoctorRegistrationScreen extends StatefulWidget {
  const DoctorRegistrationScreen({super.key, this.startStep = 1});

  final int startStep;

  @override
  State<DoctorRegistrationScreen> createState() =>
      _DoctorRegistrationScreenState();
}

class _DoctorRegistrationScreenState extends State<DoctorRegistrationScreen> {
  final _ui = ScreenStateCubit({
    'step': 1,
    'agreed': false,
    'specialty': null,
    'proof': null,
    'uploaded': false,
    'busy': false,
    'error': null
  });
  static const _maxProofBytes = 700 * 1024;
  int get step => _ui.read<int>('step');
  bool get agreed => _ui.read<bool>('agreed');
  String? get specialty => _ui.read<String?>('specialty');
  bool get uploaded => _ui.read<bool>('uploaded');
  PlatformFile? get selectedProof => _ui.read<PlatformFile?>('proof');
  bool get busy => _ui.read<bool>('busy');
  String? get error => _ui.read<String?>('error');

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  final licenseController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    licenseController.dispose();
    _ui.close();
    super.dispose();
  }

  void goBack() {
    if (step > 1) {
      _ui.change({'step': step - 1, 'error': null});
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> selectProof() async {
    if (busy) return;

    final choosePdf = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Upload practice certificate',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose PDF from Files or photo from Gallery (max 500 KB).',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.picture_as_pdf_outlined,
                  color: Color(0xFF7C3AED)),
              title: const Text('Choose PDF document'),
              subtitle: const Text('Browse Files / Downloads'),
              onTap: () => Navigator.of(sheetContext).pop(true),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading:
                  const Icon(Icons.image_outlined, color: Color(0xFF7C3AED)),
              title: const Text('Choose image'),
              subtitle: const Text('Choose JPG, JPEG or PNG'),
              onTap: () => Navigator.of(sheetContext).pop(false),
            ),
          ],
        ),
      ),
    );

    if (!mounted || choosePdf == null) return;

    try {
      final selected = await FilePicker.pickFile(
        type: choosePdf ? FileType.any : FileType.image,
      );
      if (!mounted || selected == null) return;

      final ext = path.extension(selected.name).toLowerCase();
      final accepted =
          choosePdf ? ext == '.pdf' : {'.jpg', '.jpeg', '.png'}.contains(ext);
      if (!accepted) {
        _ui.set(
          'error',
          choosePdf
              ? 'Please select a PDF document from Files.'
              : 'Please select a JPG or PNG image.',
        );
        return;
      }
      final length = await selected.length();

      if (!mounted) return;

      if (length != null && length > _maxProofBytes) {
        _ui.set('error', 'Certificate must be smaller than 700 KB.');
        return;
      }

      _ui.change({'proof': selected, 'uploaded': true, 'error': null});
    } catch (e) {
      if (mounted) {
        _ui.set('error', 'Could not choose certificate: $e');
      }
    }
  }

  // Future<String> saveProof(PlatformFile file) async {
  //   final bytes = await file.readAsBytes();
  //   if (bytes.isEmpty || bytes.length > 10 * 1024 * 1024) {
  //     throw StateError(
  //         'Certificate must be a non-empty PDF or image, max 10 MB.');
  //   }
  //   final ext = path.extension(file.name).toLowerCase();
  //   if (!{'.pdf', '.jpg', '.jpeg', '.png'}.contains(ext)) {
  //     throw StateError('Only PDF, JPG and PNG certificates are supported.');
  //   }
  //   final dir = Directory(path.join(
  //     (await getApplicationSupportDirectory()).path,
  //     'doctor_credentials',
  //   ));
  //   await dir.create(recursive: true);
  //   final safeName = 'certificate_${DateTime.now().microsecondsSinceEpoch}$ext';
  //   final localFile = File(path.join(dir.path, safeName));
  //   await localFile.writeAsBytes(bytes, flush: true);
  //   return localFile.path;
  // }

  Future<void> next() async {
    if (busy) return;
    String? msg;

    if (step == 1) {
      final email = emailController.text.trim();
      final pass = passwordController.text;
      final digits = phoneController.text.replaceAll(RegExp(r'\D'), '');

      if (nameController.text.trim().isEmpty) {
        msg = 'Please enter your full name.';
      } else if (!email.contains('@') || !email.contains('.')) {
        msg = 'Please enter a valid work email.';
      } else if (digits.length < 11 || digits.length > 13) {
        msg = 'Please enter a valid mobile number.';
      } else if (pass.length < 8 ||
          !RegExp(r'\d').hasMatch(pass) ||
          !RegExp(r'[A-Z]').hasMatch(pass)) {
        msg = 'Password needs 8+ characters, a number and an uppercase letter.';
      } else if (pass != confirmController.text) {
        msg = 'Passwords do not match.';
      } else if (!agreed) {
        msg = 'Please agree to the Terms & Privacy Policy.';
      }
    } else if (step == 2) {
      if (specialty == null) {
        msg = 'Please select your specialty.';
      } else if (licenseController.text.trim().isEmpty) {
        msg = 'Please enter your medical license number.';
      }
    } else {
      if (!uploaded || selectedProof == null)
        msg = 'Please upload a clear PDF or photo of your license to practise.';
    }

    _ui.set('error', msg);
    if (msg != null) return;

    if (step < 3) {
      _ui.set('step', step + 1);
    } else {
      _ui.set('busy', true);
      final proofBytes = await selectedProof!.readAsBytes();

      if (proofBytes.isEmpty || proofBytes.length > 500 * 1024) {
        _ui.set(
            'error', 'Certificate must be non-empty and smaller than 500 KB.');
        return;
      }

      final proofBase64 = base64Encode(proofBytes);
      try {
        final proofBytes = await selectedProof!.readAsBytes();
        final proofBase64 = base64Encode(proofBytes);
        final failure = await context.read<AuthCubit>().register(
              email: emailController.text.trim(),
              password: passwordController.text,
              name: nameController.text.trim(),
              role: 'doctor',
              specialty: specialty,
              license: licenseController.text.trim(),
              proofName: selectedProof!.name,
              proofBase64: proofBase64,
            );

        if (!mounted) return;

        if (failure != null) {
          _ui.set('error', failure);
          return;
        }

        Navigator.of(context).pushNamedAndRemoveUntil(
          '/doctor/access-pending',
          (_) => false,
        );
      } catch (e) {
        if (mounted) {
          _ui.set('error', 'Unable to create doctor account: $e');
        }
      } finally {
        if (mounted) _ui.set('busy', false);
      }
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ScreenStateCubit, ScreenUiState>(
        bloc: _ui,
        builder: (context, _) => _buildPage(context),
      );

  Widget _buildPage(BuildContext context) {
    const grey = Color(0xFF8A8A99);
    const stepNames = ['Account', 'Profile', 'Verification'];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEEF0F7), Color(0xFFE6DDF8), Color(0xFFDCCFF7)],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        onTap: goBack,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back, size: 16),
                        ),
                      ),
                    ),
                    const Text(
                      'Doctor registration',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: List.generate(
                    3,
                    (i) => Expanded(
                      child: Container(
                        height: 3,
                        margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                        decoration: BoxDecoration(
                          color: step >= i + 1
                              ? const Color(0xFF07070F)
                              : Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Step $step of 3 · ${stepNames[step - 1]}',
                  style: const TextStyle(fontSize: 10, color: grey),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (step > 1) ...[
                          const Text(
                            'Apply as a Doctor',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF0B0B14),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (step == 1) ...[
                          const Text('Full name',
                              style: TextStyle(fontSize: 10, color: grey)),
                          const SizedBox(height: 6),
                          Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: nameController,
                              style: const TextStyle(fontSize: 12),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Dr. Sara Hassan',
                                hintStyle: TextStyle(fontSize: 12, color: grey),
                                prefixIcon: Icon(Icons.person_outline,
                                    size: 16, color: Color(0xFF55556A)),
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 13),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text('Work email',
                              style: TextStyle(fontSize: 10, color: grey)),
                          const SizedBox(height: 6),
                          Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(fontSize: 12),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'dr.sara@clinic.com',
                                hintStyle: TextStyle(fontSize: 12, color: grey),
                                prefixIcon: Icon(Icons.mail_outline,
                                    size: 16, color: Color(0xFF55556A)),
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 13),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text('Mobile number',
                              style: TextStyle(fontSize: 10, color: grey)),
                          const SizedBox(height: 6),
                          Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: phoneController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(fontSize: 12),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: '+20 100 000 0000',
                                hintStyle: TextStyle(fontSize: 12, color: grey),
                                prefixIcon: Icon(Icons.phone_outlined,
                                    size: 16, color: Color(0xFF55556A)),
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 13),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text('Password',
                              style: TextStyle(fontSize: 10, color: grey)),
                          const SizedBox(height: 6),
                          Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: passwordController,
                              obscureText: true,
                              style: const TextStyle(fontSize: 12),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'At least 8 characters',
                                hintStyle: TextStyle(fontSize: 12, color: grey),
                                prefixIcon: Icon(Icons.lock_outline,
                                    size: 16, color: Color(0xFF55556A)),
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 13),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text('Confirm password',
                              style: TextStyle(fontSize: 10, color: grey)),
                          const SizedBox(height: 6),
                          Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: confirmController,
                              obscureText: true,
                              style: const TextStyle(fontSize: 12),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Repeat password',
                                hintStyle: TextStyle(fontSize: 12, color: grey),
                                prefixIcon: Icon(Icons.lock_outline,
                                    size: 16, color: Color(0xFF55556A)),
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 13),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          GestureDetector(
                            onTap: () => _ui.set('agreed', !agreed),
                            child: Row(
                              children: [
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: agreed
                                        ? const Color(0xFF07070F)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: agreed
                                          ? const Color(0xFF07070F)
                                          : const Color(0xFFB5B5C3),
                                    ),
                                  ),
                                  child: agreed
                                      ? const Icon(Icons.check,
                                          size: 12, color: Colors.white)
                                      : null,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'I agree to the Terms & Privacy Policy',
                                  style: TextStyle(
                                      fontSize: 10, color: Color(0xFF55556A)),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (step == 2) ...[
                          const Text('Specialty',
                              style: TextStyle(fontSize: 10, color: grey)),
                          const SizedBox(height: 6),
                          Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: specialty,
                                isExpanded: true,
                                icon: const Icon(Icons.keyboard_arrow_down,
                                    size: 18),
                                style: const TextStyle(
                                    fontSize: 12, color: Color(0xFF0B0B14)),
                                hint: const Row(
                                  children: [
                                    Icon(Icons.medical_services_outlined,
                                        size: 16, color: Color(0xFF55556A)),
                                    SizedBox(width: 10),
                                    Text('Select specialty',
                                        style: TextStyle(
                                            fontSize: 12, color: grey)),
                                  ],
                                ),
                                items: const [
                                  'Allergy & Immunology',
                                  'Cardiology',
                                  'Dermatology',
                                  'Internal Medicine',
                                  'Neurology',
                                  'Pediatrics',
                                ]
                                    .map((s) => DropdownMenuItem(
                                        value: s, child: Text(s)))
                                    .toList(),
                                onChanged: (v) => _ui.set('specialty', v),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text('Medical license number',
                              style: TextStyle(fontSize: 10, color: grey)),
                          const SizedBox(height: 6),
                          Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: licenseController,
                              style: const TextStyle(fontSize: 12),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'EG-000000',
                                hintStyle: TextStyle(fontSize: 12, color: grey),
                                prefixIcon: Icon(Icons.badge_outlined,
                                    size: 16, color: Color(0xFF55556A)),
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 13),
                              ),
                            ),
                          ),
                        ],
                        if (step == 3) ...[
                          const Text.rich(
                            TextSpan(
                              style: TextStyle(fontSize: 10, color: grey),
                              children: [
                                TextSpan(
                                    text:
                                        'Professional practice certificate  '),
                                TextSpan(
                                  text: '* Required',
                                  style: TextStyle(
                                      color: Color(0xFFD62839),
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: selectProof,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7F3FF),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: error != null && !uploaded
                                      ? const Color(0xFFD62839)
                                      : const Color(0xFFCDBDF5),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: uploaded
                                          ? const Color(0xFFD9F2E6)
                                          : const Color(0xFFEDE5FB),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      uploaded
                                          ? Icons.check
                                          : Icons.upload_outlined,
                                      size: 18,
                                      color: uploaded
                                          ? const Color(0xFF16A34A)
                                          : const Color(0xFF7C3AED),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          uploaded
                                              ? (selectedProof?.name ??
                                                  'Certificate selected')
                                              : 'Upload practice certificate',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 11),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          uploaded
                                              ? 'Tap to replace file'
                                              : 'Choose PDF from Files or photo from Gallery (max 10 MB)',
                                          style: const TextStyle(
                                              fontSize: 9, color: grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
                if (error != null) ...[
                  Text(
                    error!,
                    style:
                        const TextStyle(fontSize: 10, color: Color(0xFFD62839)),
                  ),
                  const SizedBox(height: 8),
                ],
                InkWell(
                  onTap: busy ? null : next,
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.only(left: 22, right: 8),
                    decoration: BoxDecoration(
                      color: step == 3
                          ? const Color(0xFF1B2554)
                          : const Color(0xFF07070F),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            busy
                                ? 'Saving certificate...'
                                : (step == 3
                                    ? 'Submit certificate'
                                    : 'Continue'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_forward,
                              size: 15, color: Color(0xFF0B0B14)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
