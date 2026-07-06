import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:universal_html/html.dart' as html;
import 'onboarding_screen.dart'; // Separate onboarding file
import 'home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

// ─────────────────────────────────────────────
// DESIGN TOKENS
// ─────────────────────────────────────────────
class AppColors {
  static const bg = Color(0xFF07070F);
  static const surface = Color(0xFF0F0F1A);
  static const card = Color(0xFF13131F);
  static const violet = Color(0xFF7C3AED);
  static const violetLight = Color(0xFF9F67FF);
  static const cyan = Color(0xFF06B6D4);
  static const cyanLight = Color(0xFF67E8F9);
  static const textPrimary = Color(0xFFF1F0FF);
  static const textSecondary = Color(0xFF94A3B8);
  static const border = Color(0xFF1E1E30);
  static const success = Color(0xFF10B981);
  static const error = Color(0xFFEF4444);

  static const gradientPrimary = LinearGradient(
    colors: [violet, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ─────────────────────────────────────────────
// APP ROOT
// ─────────────────────────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Free AI Humanizer | Humanize AI Text Online for Free',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.violet,
          secondary: AppColors.cyan,
          background: AppColors.bg,
        ),
      ),
      home: const HomePage(), // from onboarding_screen.dart
    );
  }
}

// ─────────────────────────────────────────────
// API SERVICE
// ─────────────────────────────────────────────
class HumanizeFileResult {
  final bool isFile;
  final String data;
  HumanizeFileResult({required this.isFile, required this.data});
}

class ApiService {
   static const String baseUrl = 'https://welcoming-passion-production-a389.up.railway.app/api/humanize';
  // static const String baseUrl = 'http://localhost:3000/api/humanize';
  static Future<String?> humanizeRawText(String text) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'textInput': text}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['result']?.toString() ?? data['humanizedText']?.toString();
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['error'] ?? 'Server error occurred');
    }
  }

  static Future<HumanizeFileResult?> humanizeFile(
      Uint8List fileBytes, String fileName) async {
    var request = http.MultipartRequest('POST', Uri.parse(baseUrl));
    request.files.add(
        http.MultipartFile.fromBytes('file', fileBytes, filename: fileName));
    var streamed = await request.send();
    var response = await http.Response.fromStream(streamed);
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return HumanizeFileResult(
        isFile: data['isFile'] ?? false,
        data: data['result'] ?? '',
      );
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['error'] ?? 'Server error processing file');
    }
  }
}

// ─────────────────────────────────────────────
// HUMANIZER SCREEN
// ─────────────────────────────────────────────
class HumanizerScreen extends StatefulWidget {
  const HumanizerScreen({Key? key}) : super(key: key);

  @override
  State<HumanizerScreen> createState() => _HumanizerScreenState();
}

class _HumanizerScreenState extends State<HumanizerScreen>
    with TickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  String _outputText = '';
  bool _isLoading = false;
  bool _hasResult = false;
  String _loadingMsg = 'Processing with Groq engine…';

  late AnimationController _shimmerController;
  late AnimationController _resultController;
  late Animation<double> _resultFade;
  late Animation<Offset> _resultSlide;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _resultController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _resultFade =
        CurvedAnimation(parent: _resultController, curve: Curves.easeOut);
    _resultSlide =
        Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(
          CurvedAnimation(parent: _resultController, curve: Curves.easeOut),
        );
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _resultController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _processText() async {
    if (_textController.text.trim().isEmpty) {
      _showSnack('Please paste some text first.', isError: true);
      return;
    }
    setState(() {
      _isLoading = true;
      _hasResult = false;
      _loadingMsg = 'Processing with Groq engine…';
    });
    try {
      final result = await ApiService.humanizeRawText(_textController.text);
      setState(() {
        _outputText = result ?? 'No response received.';
        _hasResult = true;
      });
      _resultController.forward(from: 0);
      _showSnack('Text humanized successfully!');
    } catch (e) {
      setState(() {
        _outputText = e.toString().replaceFirst('Exception: ', '');
        _hasResult = true;
      });
      _resultController.forward(from: 0);
      _showSnack('Connection error. Check backend.', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickAndProcessFile() async {
    try {
      FilePickerResult? fileSelection = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['docx'],
        withData: true,
      );

      if (fileSelection != null && fileSelection.files.single.bytes != null) {
        setState(() {
          _isLoading = true;
          _hasResult = false;
          _loadingMsg = 'Chunking & humanizing document…';
        });
        final platformFile = fileSelection.files.single;
        final result =
        await ApiService.humanizeFile(platformFile.bytes!, platformFile.name);

        if (result != null) {
          if (result.isFile) {
            _triggerWebDownload(result.data, platformFile.name);
            setState(() {
              _outputText =
              '✓ Document processed and downloaded as: humanized_${platformFile.name}';
              _hasResult = true;
            });
          } else {
            setState(() {
              _outputText = result.data;
              _hasResult = true;
            });
          }
          _resultController.forward(from: 0);
          _showSnack('Document humanized!');
        }
      }
    } catch (e) {
      setState(() {
        _outputText = e.toString().replaceFirst('Exception: ', '');
        _hasResult = true;
      });
      _resultController.forward(from: 0);
      _showSnack('File error. Check format.', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _triggerWebDownload(String base64String, String originalName) {
    try {
      final clean = base64String.replaceAll('\n', '').replaceAll('\r', '');
      final bytes = base64.decode(clean);
      final blob = html.Blob([bytes],
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document');
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute("download", "humanized_$originalName")
        ..click();
      html.Url.revokeObjectUrl(url);
    } catch (e) {
      _showSnack('Download failed: $e', isError: true);
    }
  }

  void _copyOutput() {
    if (_outputText.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _outputText));
    _showSnack('Copied to clipboard!');
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_rounded,
              color: isError ? AppColors.error : AppColors.success,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                msg,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.card,
        behavior: SnackBarBehavior.floating,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // Subtle radial background glow
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.6, -0.8),
                radius: 1.0,
                colors: [
                  Color(0x207C3AED),
                  AppColors.bg,
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTopBar(),
                Expanded(
                  child: _isLoading
                      ? _buildLoadingState()
                      : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildInputCard(),
                        const SizedBox(height: 14),
                        _buildActionRow(),
                        const SizedBox(height: 28),
                        _buildOutputSection(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                shaderCallback: (b) =>
                    AppColors.gradientPrimary.createShader(b),
                child: const Text(
                  'humanize.ai',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                    color: Colors.white,
                  ),
                ),
              ),
              const Text(
                'AI Text Humanizer Studio',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Live status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: AppColors.success.withOpacity(0.3), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Live',
                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Row(
              children: [
                const Icon(Icons.edit_note_rounded,
                    size: 16, color: AppColors.violet),
                const SizedBox(width: 8),
                const Text(
                  'Input Text',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const Spacer(),
                AnimatedBuilder(
                  animation: _textController,
                  builder: (_, __) => Text(
                    '${_textController.text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length} words',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          const Divider(color: AppColors.border, height: 1),
          TextField(
            controller: _textController,
            maxLines: 8,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textPrimary,
              height: 1.65,
            ),
            decoration: const InputDecoration(
              hintText: 'Paste your AI-generated text here…',
              hintStyle: TextStyle(color: Color(0xFF3A3A55), fontSize: 15),
              contentPadding: EdgeInsets.all(18),
              border: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow() {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: 'Humanize Text',
            icon: Icons.bolt_rounded,
            isPrimary: true,
            onTap: _processText,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionButton(
            label: 'Upload .docx',
            icon: Icons.cloud_upload_rounded,
            isPrimary: false,
            onTap: _pickAndProcessFile,
          ),
        ),
      ],
    );
  }

  Widget _buildOutputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.terminal_rounded,
                size: 15, color: AppColors.cyan),
            const SizedBox(width: 8),
            const Text(
              'Output',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
            const Spacer(),
            if (_hasResult && _outputText.isNotEmpty)
              GestureDetector(
                onTap: _copyOutput,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.violet.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColors.violet.withOpacity(0.3), width: 1),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.copy_rounded,
                          size: 12, color: AppColors.violetLight),
                      SizedBox(width: 5),
                      Text(
                        'Copy',
                        style: TextStyle(
                          color: AppColors.violetLight,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (_hasResult)
          FadeTransition(
            opacity: _resultFade,
            child: SlideTransition(
              position: _resultSlide,
              child: Container(
                padding: const EdgeInsets.all(18),
                constraints: const BoxConstraints(minHeight: 140),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: AppColors.success.withOpacity(0.25), width: 1),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.success.withOpacity(0.05),
                        blurRadius: 20)
                  ],
                ),
                child: SelectableText(
                  _outputText,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textPrimary,
                    height: 1.75,
                  ),
                ),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(32),
            constraints: const BoxConstraints(minHeight: 140),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.auto_awesome_mosaic_rounded,
                    size: 36, color: Color(0xFF2A2A42)),
                SizedBox(height: 12),
                Text(
                  'Humanized output will appear here',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: AppColors.textSecondary, fontSize: 14),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const _PulsingRings(),
          const SizedBox(height: 36),
          AnimatedBuilder(
            animation: _shimmerController,
            builder: (_, __) => ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: const [
                  AppColors.textSecondary,
                  AppColors.violetLight,
                  AppColors.cyan,
                  AppColors.textSecondary,
                ],
                stops: [
                  0.0,
                  _shimmerController.value * 0.7,
                  _shimmerController.value,
                  1.0
                ],
              ).createShader(bounds),
              child: Text(
                _loadingMsg,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'This may take a few seconds…',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PULSING LOADING RINGS
// ─────────────────────────────────────────────
class _PulsingRings extends StatefulWidget {
  const _PulsingRings();

  @override
  State<_PulsingRings> createState() => _PulsingRingsState();
}

class _PulsingRingsState extends State<_PulsingRings>
    with TickerProviderStateMixin {
  late AnimationController _c1, _c2, _c3;

  @override
  void initState() {
    super.initState();
    _c1 = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat();
    _c2 = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat();
    _c3 = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat();
    Future.delayed(const Duration(milliseconds: 300),
            () { if (mounted) _c2.forward(from: 0.2); });
    Future.delayed(const Duration(milliseconds: 600),
            () { if (mounted) _c3.forward(from: 0.4); });
  }

  @override
  void dispose() {
    _c1.dispose();
    _c2.dispose();
    _c3.dispose();
    super.dispose();
  }

  Widget _ring(AnimationController c, Color color, double maxSize) {
    return AnimatedBuilder(
      animation: c,
      builder: (_, __) => Opacity(
        opacity: (1 - c.value).clamp(0.0, 1.0),
        child: Container(
          width: maxSize * c.value,
          height: maxSize * c.value,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.6), width: 1.5),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _ring(_c1, AppColors.violet, 100),
          _ring(_c2, AppColors.cyan, 100),
          _ring(_c3, AppColors.violet, 100),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.gradientPrimary,
              boxShadow: [
                BoxShadow(
                    color: AppColors.violet.withOpacity(0.5), blurRadius: 16)
              ],
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ACTION BUTTON
// ─────────────────────────────────────────────
class _ActionButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _press;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 120));
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _press.forward(),
      onTapUp: (_) {
        _press.reverse();
        widget.onTap();
      },
      onTapCancel: () => _press.reverse(),
      child: AnimatedBuilder(
        animation: _press,
        builder: (_, child) =>
            Transform.scale(scale: 1.0 - _press.value * 0.025, child: child),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: widget.isPrimary ? AppColors.gradientPrimary : null,
            color: widget.isPrimary ? null : AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: widget.isPrimary ? Colors.transparent : AppColors.border,
              width: 1,
            ),
            boxShadow: widget.isPrimary
                ? [
              BoxShadow(
                color: AppColors.violet.withOpacity(0.35),
                blurRadius: 16,
                offset: const Offset(0, 5),
              )
            ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.icon,
                size: 17,
                color: widget.isPrimary
                    ? Colors.white
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.isPrimary
                      ? Colors.white
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}