import '../../core/care_palette.dart';
import '../../core/screen_state_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:pdfx/pdfx.dart';
import '../../core/ui.dart';
import '../../core/cv_widgets.dart';
import '../../data/medical_store.dart';
import '../../data/auth_service.dart';
import '../../data/doctor_consent_service.dart';

String _viewRoute(MedicalDocument d) {
  final ext = path.extension(d.path ?? '').toLowerCase();
  return ['.jpg', '.jpeg', '.png', '.webp'].contains(ext)
      ? '/documents/image'
      : '/documents/pdf';
}

({Color bg, Color fg, IconData icon}) _docStyle(String category) {
  switch (category) {
    case 'Imaging':
      return (
        bg: CarePalette.cvBlueChip,
        fg: CarePalette.cvBlueIcon,
        icon: Icons.image_outlined
      );
    case 'Lab report':
      return (
        bg: const Color(0xFFFFF1D6),
        fg: const Color(0xFFB77700),
        icon: Icons.description_outlined
      );
    case 'Prescription':
      return (
        bg: CarePalette.cvBgBottom,
        fg: CarePalette.cvTealDeep,
        icon: Icons.description_outlined
      );
    default:
      return (
        bg: const Color(0xFFFDE3E5),
        fg: const Color(0xFFB52E3A),
        icon: Icons.description_outlined
      );
  }
}

class _DarkRoundButton extends StatelessWidget {
  const _DarkRoundButton(
      {required this.icon, required this.onTap, required this.tooltip});
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
                color: Color(0x26FFFFFF), shape: BoxShape.circle),
            child: Icon(icon, size: 24, color: Colors.white),
          ),
        ),
      );
}

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});
  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final _ui = ScreenStateCubit({'query': '', 'filter': 'All'});
  String get query => _ui.read<String>('query');
  String get filter => _ui.read<String>('filter');
  @override
  void dispose() {
    _ui.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ScreenStateCubit, ScreenUiState>(
        bloc: _ui,
        builder: (context, _) => _buildPage(context),
      );

  Widget _buildPage(BuildContext context) => CvScaffold(
      title: 'Documents',
      action: CvCircleButton(
          icon: Icons.upload_file,
          tooltip: 'Upload document',
          onTap: () => go(context, '/documents/upload')),
      child: BlocBuilder<MedicalStore, MedicalState>(builder: (c, _) {
        final files = MedicalStore.instance.documents
            .where((d) =>
                d.title.toLowerCase().contains(query.toLowerCase()) &&
                (filter == 'All' || d.category == filter))
            .toList();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CvField('Search',
              hint: 'Search documents',
              onChanged: (value) => _ui.set('query', value)),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in [
                  'All',
                  'Lab report',
                  'Prescription',
                  'Imaging',
                  'Document'
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: CvChip(f,
                        selected: filter == f,
                        onTap: () => _ui.set('filter', f)),
                  ),
              ],
            ),
          ),
          const CvSectionLabel('Recent documents'),
          for (final d in files)
            CvListTile(
                title: d.title,
                subtitle: '${d.category} · ${d.date}',
                icon: _docStyle(d.category).icon,
                iconBg: _docStyle(d.category).bg,
                iconColor: _docStyle(d.category).fg,
                trailing: PopupMenuButton<String>(
                    icon:
                        const Icon(Icons.more_vert, color: CarePalette.cvMuted),
                    onSelected: (value) {
                      if (value == 'view') {
                        go(context, _viewRoute(d), arguments: d);
                      }
                      if (value == 'share') {
                        go(context, '/documents/share', arguments: d);
                      }
                      if (value == 'delete') {
                        MedicalStore.instance.removeDocument(d);
                      }
                    },
                    itemBuilder: (context) => [
                          for (final item in ['view', 'share', 'delete'])
                            PopupMenuItem(value: item, child: Text(item))
                        ]),
                onTap: () => go(context, _viewRoute(d), arguments: d)),
          if (files.isEmpty)
            const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                    child: Text('No matching documents',
                        style: TextStyle(color: CarePalette.cvMuted)))),
          const SizedBox(height: 8),
          CvPillButton('Upload document',
              icon: Icons.add, onTap: () => go(context, '/documents/upload')),
          const SizedBox(height: 12),
          CvPillButton('Shared access',
              secondary: true, onTap: () => go(context, '/documents/access'))
        ]);
      }));
}

class UploadDocumentScreen extends StatefulWidget {
  const UploadDocumentScreen({super.key});
  @override
  State<UploadDocumentScreen> createState() => _UploadDocumentScreenState();
}

class _UploadDocumentScreenState extends State<UploadDocumentScreen> {
  final title = TextEditingController();
  final _ui = ScreenStateCubit({
    'kind': 'Lab report',
    'fileName': null,
    'picking': false,
    'selectedFile': null
  });
  String get kind => _ui.read<String>('kind');
  String? get fileName => _ui.read<String?>('fileName');
  bool get picking => _ui.read<bool>('picking');
  PlatformFile? get selectedFile => _ui.read<PlatformFile?>('selectedFile');

  Future<void> selectFile() async {
    _ui.set('picking', true);
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
      );
      if (!mounted || file == null) return;
      _ui.change({'selectedFile': file, 'fileName': file.name});
      if (title.text.trim().isEmpty) {
        title.text = path.basenameWithoutExtension(file.name);
      }
    } catch (e) {
      if (mounted) message(context, 'Cannot choose file: $e');
    } finally {
      if (mounted) _ui.set('picking', false);
    }
  }

  @override
  void dispose() {
    title.dispose();
    _ui.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ScreenStateCubit, ScreenUiState>(
        bloc: _ui,
        builder: (context, _) => _buildPage(context),
      );

  Widget _buildPage(BuildContext context) => CvScaffold(
      title: 'Upload document',
      bottom: CvPillButton(picking ? 'Choosing…' : 'Save document',
          onTap: () async {
        if (selectedFile == null) {
          message(context, 'Select a real PDF or image first');
          return;
        }
        if (title.text.trim().isEmpty) {
          message(context, 'Enter a document name');
          return;
        }
        try {
          final folder = await getApplicationDocumentsDirectory();
          final ext = path.extension(selectedFile!.name).toLowerCase();
          final dest = path.join(folder.path,
              'careVault_${DateTime.now().microsecondsSinceEpoch}$ext');
          final bytes = await selectedFile!.readAsBytes();
          await File(dest).writeAsBytes(bytes, flush: true);
          MedicalStore.instance
              .addDocument(title.text.trim(), category: kind, path: dest);
          if (context.mounted) {
            message(context, 'Saved to local app storage');
            Navigator.pop(context);
          }
        } catch (e) {
          if (context.mounted) message(context, 'File save failed: $e');
        }
      }),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GestureDetector(
            onTap: selectFile,
            child: Container(
                height: 190,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x1417877F),
                          blurRadius: 14,
                          offset: Offset(0, 2))
                    ]),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                              color: CarePalette.cvBlueChip,
                              shape: BoxShape.circle),
                          child: const Icon(Icons.cloud_upload_outlined,
                              color: CarePalette.cvBlueIcon, size: 30)),
                      const SizedBox(height: 12),
                      Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                              fileName ?? 'Tap to choose a medical file',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: CarePalette.cvInk))),
                      const SizedBox(height: 4),
                      const Text('PDF, JPG, PNG, WEBP',
                          style: TextStyle(
                              color: CarePalette.cvMuted, fontSize: 13))
                    ]))),
        const SizedBox(height: 16),
        CvField('Document name',
            controller: title, hint: 'e.g. Blood test results'),
        const CvSectionLabel('File type'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final f in ['Lab report', 'Prescription', 'Imaging', 'Document'])
            CvChip(f, selected: kind == f, onTap: () => _ui.set('kind', f))
        ]),
        const SizedBox(height: 16),
        const Center(
            child: Text(
                'Files are copied to local app storage. No cloud upload or encryption is configured.',
                textAlign: TextAlign.center,
                style: TextStyle(color: CarePalette.cvMuted, fontSize: 12)))
      ]));
}

class UploadProgressScreen extends StatefulWidget {
  const UploadProgressScreen(
      {super.key, required this.name, required this.kind});
  final String name, kind;
  @override
  State<UploadProgressScreen> createState() => _UploadProgressScreenState();
}

class _UploadProgressScreenState extends State<UploadProgressScreen> {
  final _ui = ScreenStateCubit({'uploaded': false});
  bool get uploaded => _ui.read<bool>('uploaded');
  @override
  void dispose() {
    _ui.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ScreenStateCubit, ScreenUiState>(
        bloc: _ui,
        builder: (context, _) => _buildPage(context),
      );

  Widget _buildPage(BuildContext context) => CvScaffold(
      title: 'Upload progress',
      bottom: Column(mainAxisSize: MainAxisSize.min, children: [
        CvPillButton(uploaded ? 'View documents' : 'Finish upload', onTap: () {
          if (uploaded) {
            Navigator.of(context).pushNamedAndRemoveUntil(
                '/documents', (route) => route.isFirst);
            return;
          }
          MedicalStore.instance.addDocument(widget.name, category: widget.kind);
          _ui.set('uploaded', true);
          message(context, 'Document added to the local demo list');
        }),
        if (!uploaded) ...[
          const SizedBox(height: 12),
          CvPillButton('Cancel',
              secondary: true, onTap: () => Navigator.pop(context))
        ],
      ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const CvSectionLabel('Uploading'),
        CvListTile(
            title: widget.name,
            subtitle: widget.kind,
            icon: Icons.description_outlined,
            iconBg: CarePalette.cvBlueChip,
            iconColor: CarePalette.cvBlueIcon,
            trailing: CvTag(uploaded ? 'Completed' : 'Ready',
                tone: uploaded ? CvTone.green : CvTone.blue)),
        const SizedBox(height: 4),
        ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
                value: uploaded ? 1 : 0.35,
                minHeight: 8,
                color: CarePalette.cvTeal,
                backgroundColor: const Color(0xFFEEF1FA))),
        const SizedBox(height: 22),
        const Text('This is a UI demo, not a real network transfer.',
            style: TextStyle(color: CarePalette.cvMuted, fontSize: 12))
      ]));
}

class ImageViewerScreen extends StatelessWidget {
  const ImageViewerScreen({super.key, this.document});
  final MedicalDocument? document;
  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: CarePalette.dark,
      body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF17405F), Color(0xFF071626)])),
          child: SafeArea(
              child: Column(children: [
            Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(children: [
                  InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.maybePop(context),
                      child: Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                              color: Color(0x26FFFFFF), shape: BoxShape.circle),
                          child: const Icon(Icons.chevron_left_rounded,
                              size: 22, color: Colors.white))),
                  Expanded(
                      child: Text(document?.title ?? 'Image',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.white))),
                  const SizedBox(width: 44),
                ])),
            Expanded(
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Container(
                            width: double.infinity,
                            color: const Color(0x14FFFFFF),
                            child: Center(
                                child: document?.path != null &&
                                        File(document!.path!).existsSync()
                                    ? InteractiveViewer(
                                        child: Image.file(File(document!.path!),
                                            fit: BoxFit.contain))
                                    : const Text(
                                        'No real image attached to this record',
                                        style: TextStyle(
                                            color: Colors.white70))))))),
            Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _DarkRoundButton(
                      icon: Icons.share,
                      tooltip: 'Share',
                      onTap: () =>
                          go(context, '/documents/share', arguments: document)),
                  const SizedBox(width: 16),
                  _DarkRoundButton(
                      icon: Icons.text_snippet,
                      tooltip: 'Extract text',
                      onTap: () =>
                          go(context, '/documents/ocr', arguments: document))
                ]))
          ]))));
}

class PdfViewerScreen extends StatefulWidget {
  const PdfViewerScreen({super.key, this.document});
  final MedicalDocument? document;
  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  PdfControllerPinch? controller;
  @override
  void initState() {
    super.initState();
    final f = widget.document?.path;
    if (f != null && File(f).existsSync())
      controller = PdfControllerPinch(document: PdfDocument.openFile(f));
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CvScaffold(
      title: widget.document?.title ?? 'PDF viewer',
      scroll: false,
      bottom: CvPillButton('Share',
          onTap: () =>
              go(context, '/documents/share', arguments: widget.document)),
      child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                  width: double.infinity,
                  color: Colors.white,
                  child: controller == null
                      ? const Center(
                          child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                  'No real PDF is attached to this record',
                                  textAlign: TextAlign.center,
                                  style:
                                      TextStyle(color: CarePalette.cvMuted))))
                      : PdfViewPinch(controller: controller!)))));
}

class OcrScreen extends StatelessWidget {
  const OcrScreen({super.key, this.document});
  final MedicalDocument? document;
  @override
  Widget build(BuildContext context) => CvScaffold(
      title: 'Extracted text',
      scroll: false,
      bottom: CvPillButton('Back to documents',
          onTap: () => go(context, '/documents')),
      child: Center(
          child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                    width: 94,
                    height: 94,
                    decoration: const BoxDecoration(
                        color: CarePalette.cvBlueChip, shape: BoxShape.circle),
                    child: const Icon(Icons.text_snippet_outlined,
                        size: 42, color: CarePalette.cvBlueIcon)),
                const SizedBox(height: 22),
                const Text('OCR is not connected',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: CarePalette.cvInk)),
                const SizedBox(height: 12),
                const Text(
                    'The original PDF or image can be viewed locally. Text extraction requires a separate OCR integration; no sample lab values will be presented as real results.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14, height: 1.5, color: CarePalette.cvMuted)),
              ]))));
}

// class ShareDoctorScreen extends StatefulWidget {
//   const ShareDoctorScreen({super.key, this.document});
//   final MedicalDocument? document;
//   @override
//   State<ShareDoctorScreen> createState() => _ShareDoctorScreenState();
// }

// class _ShareDoctorScreenState extends State<ShareDoctorScreen> {
//   final _ui =
//       ScreenStateCubit({'doctor': 'Dr. Carly Walsh', 'allowDownload': false});
//   String get doctor => _ui.read<String>('doctor');
//   bool get allowDownload => _ui.read<bool>('allowDownload');
//   @override
//   void dispose() {
//     _ui.close();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) =>
//       BlocBuilder<ScreenStateCubit, ScreenUiState>(
//         bloc: _ui,
//         builder: (context, _) => _buildPage(context),
//       );

//   Widget _buildPage(BuildContext context) => AppShell(
//       title: 'Share with doctor',
//       child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//         TileCard(
//             title: widget.document?.title ?? 'Selected medical document',
//             subtitle: 'Selected document',
//             icon: Icons.description_outlined),
//         const SectionTitle('Select doctor'),
//         for (final d in ['Dr. Carly Walsh', 'Dr. Yara Wahab'])
//           RadioListTile<String>(
//               title: Text(d),
//               subtitle: const Text('Demo directory — no real access granted'),
//               value: d,
//               groupValue: doctor,
//               onChanged: (v) => _ui.set('doctor', v!),
//               activeColor: blue),
//         const SectionTitle('Access duration'),
//         const TileCard(
//             title: '7 days',
//             subtitle: 'Temporary sharing permission',
//             icon: Icons.schedule),
//         SwitchListTile(
//             title: const Text('Allow download'),
//             subtitle: const Text('Doctor can download the document'),
//             value: allowDownload,
//             onChanged: (v) => _ui.set('allowDownload', v)),
//         const SizedBox(height: 25),
//         ActionPill('Share securely', icon: Icons.lock_outline, onTap: () {
//           if (widget.document != null)
//             MedicalStore.instance.shareDocument(widget.document!);
//           message(context,
//               'Local sharing flag saved only. No file was sent to $doctor');
//           go(context, '/documents/access');
//         })
//       ]));
// }

// class SharedAccessScreen extends StatelessWidget {
//   const SharedAccessScreen({super.key});
//   @override
//   Widget build(BuildContext context) => AppShell(
//       title: 'Shared access',
//       child: BlocBuilder<MedicalStore, MedicalState>(
//           builder: (c, _) => Column(children: [
//                 const SectionTitle('Who can access your documents'),
//                 for (final d in MedicalStore.instance.accessDoctors)
//                   TileCard(
//                       title: d,
//                       subtitle: 'Verified doctor · Limited access',
//                       icon: Icons.person_outline,
//                       trailing: TextButton(
//                           onPressed: () => showDialog(
//                               context: context,
//                               builder: (dialog) => AlertDialog(
//                                       title: const Text('Revoke access?'),
//                                       content: Text('Remove access for $d?'),
//                                       actions: [
//                                         TextButton(
//                                             onPressed: () =>
//                                                 Navigator.pop(dialog),
//                                             child: const Text('Cancel')),
//                                         TextButton(
//                                             onPressed: () {
//                                               MedicalStore.instance
//                                                   .revokeAccess(d);
//                                               Navigator.pop(dialog);
//                                             },
//                                             child: const Text('Revoke'))
//                                       ])),
//                           child: const Text('Revoke'))),
//                 if (MedicalStore.instance.accessDoctors.isEmpty)
//                   const TileCard(
//                       title: 'No shared doctors',
//                       subtitle: 'Access has been revoked',
//                       icon: Icons.lock),
//                 const SectionTitle('Shared documents'),
//                 for (final f
//                     in MedicalStore.instance.documents.where((d) => d.shared))
//                   TileCard(
//                       title: f.title,
//                       subtitle: 'Shared access active',
//                       icon: Icons.folder_shared),
//                 const SizedBox(height: 15),
//                 ActionPill('Manage documents',
//                     onTap: () => go(context, '/documents'), secondary: true)
//               ])));
// }

class ShareDoctorScreen extends StatefulWidget {
  const ShareDoctorScreen({super.key, this.document});

  final MedicalDocument? document;

  @override
  State<ShareDoctorScreen> createState() => _ShareDoctorScreenState();
}

class _ShareDoctorScreenState extends State<ShareDoctorScreen> {
  late Future<List<Map<String, dynamic>>> _doctorsFuture;

  String? _selectedDoctorUid;
  String? _selectedDoctorName;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _doctorsFuture = AuthService.instance.localAccounts('doctor');
  }

  Future<void> _shareAccess() async {
    if (_selectedDoctorUid == null || _selectedDoctorName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a doctor first')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      await DoctorConsentService.instance.grantAccess(
        doctorUid: _selectedDoctorUid!,
        doctorName: _selectedDoctorName!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Medical record access granted successfully'),
        ),
      );

      Navigator.pushReplacementNamed(context, '/documents/access');
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not grant access: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CvScaffold(
      title: 'Share with doctor',
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _doctorsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load doctors'),
            );
          }

          final doctors = snapshot.data ?? [];

          if (doctors.isEmpty) {
            return const Center(
              child: Text('No registered doctors found'),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CvListTile(
                title: 'Medical record access',
                subtitle: 'You control who can view your medical information',
                icon: Icons.lock_outline,
                iconBg: CarePalette.cvBlueChip,
                iconColor: CarePalette.cvBlueIcon,
              ),
              const CvSectionLabel('Select doctor'),
              for (final d in doctors)
                CvListTile(
                  title: d['name']?.toString() ?? 'Doctor',
                  subtitle: d['specialty']?.toString() ?? 'General doctor',
                  icon: Icons.person_outline,
                  iconBg: CarePalette.cvBlueChip,
                  iconColor: CarePalette.cvBlueIcon,
                  trailing: _selectedDoctorUid == d['uid'].toString()
                      ? const CvTag('Selected')
                      : null,
                  onTap: () {
                    setState(() {
                      _selectedDoctorUid = d['uid'].toString();
                      _selectedDoctorName = d['name']?.toString();
                    });
                  },
                ),
              const CvSectionLabel('Access duration'),
              const CvListTile(
                title: '7 days',
                subtitle: 'Temporary access to your medical record',
                icon: Icons.schedule,
              ),
              const SizedBox(height: 8),
              CvPillButton(
                'Approve and share',
                icon: Icons.lock_outline,
                onTap: () {
                  if (!_loading) {
                    _shareAccess();
                  }
                },
              ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class RestrictedAccessScreen extends StatelessWidget {
  const RestrictedAccessScreen({super.key});
  @override
  Widget build(BuildContext context) => CvScaffold(
      title: 'Document',
      scroll: false,
      bottom: Column(mainAxisSize: MainAxisSize.min, children: [
        CvPillButton('Back to my documents',
            onTap: () => go(context, '/documents')),
        const SizedBox(height: 12),
        CvPillButton('Request access',
            secondary: true,
            onTap: () => message(context,
                'Request access requires backend and user authentication'))
      ]),
      child: Center(
          child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                    width: 94,
                    height: 94,
                    decoration: const BoxDecoration(
                        color: Color(0xFFFDE3E5), shape: BoxShape.circle),
                    child: const Icon(Icons.lock_outline,
                        size: 42, color: Color(0xFFB52E3A))),
                const SizedBox(height: 22),
                const Text('Access restricted',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: CarePalette.cvInk)),
                const SizedBox(height: 10),
                const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                        'This file is protected. Only approved doctors or the document owner can view it.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: CarePalette.cvMuted))),
                const SizedBox(height: 22),
                const CvListTile(
                    title: 'Unauthorised request',
                    subtitle: 'Access denied for this document',
                    icon: Icons.shield_outlined,
                    iconBg: Color(0xFFFDE3E5),
                    iconColor: Color(0xFFB52E3A)),
              ]))));
}
