import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/primary_button.dart';
import 'register_screen.dart';

class _LanguageOption {
  final String name;
  final String nativeLabel;

  const _LanguageOption(this.name, this.nativeLabel);
}

const List<_LanguageOption> _languages = [
  _LanguageOption('English', 'Hi'),
  _LanguageOption('Hindi', 'नमस्ते'),
  _LanguageOption('Bengali', 'হ্যালো'),
  _LanguageOption('Kannada', 'ನಮಸ್ಕಾರ'),
  _LanguageOption('Punjabi', 'ਸਤਿ ਸ੍ਰੀ ਅਕਾਲ'),
  _LanguageOption('Tamil', 'வணக்கம்'),
  _LanguageOption('Telugu', 'హలో'),
  _LanguageOption('French', 'Bonjour'),
  _LanguageOption('Spanish', 'Hola'),
];

/// Frame 01: Choose Your Language screen.
class LanguageScreen extends ConsumerStatefulWidget {
  final bool isFromSettings;

  const LanguageScreen({super.key, this.isFromSettings = false});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = ref.read(authProvider).selectedLanguage ?? 'English';
  }

  Future<void> _onConfirm() async {
    await ref.read(authProvider.notifier).selectLanguage(_selected);
    if (!mounted) return;
    if (widget.isFromSettings) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              const Text(
                'Choose Your Language',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _languages.length,
                    itemBuilder: (context, index) {
                      final lang = _languages[index];
                      final isSelected = _selected == lang.name;
                      return InkWell(
                        onTap: () => setState(() => _selected = lang.name),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lang.name,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      lang.nativeLabel,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected ? Colors.black : Colors.white,
                                  border: Border.all(
                                    color: Colors.black,
                                    width: 1.5,
                                  ),
                                ),
                                child: isSelected
                                    ? Center(
                                        child: Container(
                                          width: 7,
                                          height: 7,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const Spacer(),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Select',
                onPressed: _onConfirm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
