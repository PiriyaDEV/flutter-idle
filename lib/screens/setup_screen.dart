// lib/screens/setup_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/idol.dart';
import '../services/game_state.dart';
import '../utils/theme.dart';
import 'audition_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  int _step = 0;
  final _agencyController = TextEditingController(text: 'Star Rising Agency');
  final _groupController = TextEditingController(text: 'BLOSSOM');
  GroupStyle _selectedStyle = GroupStyle.cute;
  int _selectedSize = 4;
  // Gender mix
  int _femaleCount = 3;
  int _maleCount = 1;

  final List<Map<String, dynamic>> _styles = [
    {'style': GroupStyle.cute, 'emoji': '🌸', 'name': 'Cute', 'desc': 'Sweet & adorable vibes'},
    {'style': GroupStyle.hiphop, 'emoji': '🔥', 'name': 'Hip-Hop', 'desc': 'Street & swag'},
    {'style': GroupStyle.traditional, 'emoji': '🌺', 'name': 'Traditional Fusion', 'desc': 'Thai culture meets pop'},
    {'style': GroupStyle.street, 'emoji': '⚡', 'name': 'Street Fashion', 'desc': 'Bangkok city vibes'},
    {'style': GroupStyle.ballad, 'emoji': '🎶', 'name': 'Ballad', 'desc': 'Emotional & heartfelt'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.1, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: _buildStep(),
                ),
              ),
            ),
            _buildNavButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Progress dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == _step ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                gradient: i <= _step ? AppTheme.mainGradient : null,
                color: i > _step ? AppTheme.bgCardLight : null,
                borderRadius: BorderRadius.circular(4),
              ),
            )),
          ),
          const SizedBox(height: 20),
          GradientText(
            'T-POP IDLE',
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          Text(
            '🇹🇭 Build your Thai idol empire',
            style: AppTheme.bodyStyle.copyWith(color: AppTheme.textSecondary),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms);
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _buildAgencyStep();
      case 1:
        return _buildStyleStep();
      case 2:
        return _buildGroupCompositionStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildAgencyStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('STEP 1', style: AppTheme.labelStyle.copyWith(color: AppTheme.primary)),
          const SizedBox(height: 8),
          Text('Name your agency', style: AppTheme.headingStyle.copyWith(fontSize: 24)),
          const SizedBox(height: 8),
          Text('Every empire starts with a name.', style: AppTheme.bodyStyle),
          const SizedBox(height: 32),
          _buildTextField(_agencyController, '🏢 Agency Name', 'e.g. Star Rising Agency'),
          const SizedBox(height: 20),
          _buildTextField(_groupController, '✨ Group Name', 'e.g. BLOSSOM'),
          const SizedBox(height: 32),
          // Preview card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppTheme.cardGradient,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: AppTheme.mainGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(child: Text('🎤', style: TextStyle(fontSize: 28))),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ValueListenableBuilder(
                      valueListenable: _agencyController,
                      builder: (_, __, ___) => Text(
                        _agencyController.text.isEmpty ? 'Your Agency' : _agencyController.text,
                        style: AppTheme.headingStyle,
                      ),
                    ),
                    ValueListenableBuilder(
                      valueListenable: _groupController,
                      builder: (_, __, ___) => Text(
                        _groupController.text.isEmpty ? 'GROUP NAME' : _groupController.text.toUpperCase(),
                        style: AppTheme.labelStyle.copyWith(color: AppTheme.primary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStyleStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('STEP 2', style: AppTheme.labelStyle.copyWith(color: AppTheme.primary)),
          const SizedBox(height: 8),
          Text('Choose your concept', style: AppTheme.headingStyle.copyWith(fontSize: 24)),
          const SizedBox(height: 8),
          Text('This shapes how the world sees your group.', style: AppTheme.bodyStyle),
          const SizedBox(height: 24),
          ..._styles.map((s) => _buildStyleCard(s)),
        ],
      ),
    );
  }

  Widget _buildStyleCard(Map<String, dynamic> s) {
    final isSelected = _selectedStyle == s['style'];
    return GestureDetector(
      onTap: () => setState(() => _selectedStyle = s['style']),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.mainGradient : null,
          color: isSelected ? null : AppTheme.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppTheme.bgCardLight,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Text(s['emoji'], style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s['name'],
                      style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  Text(s['desc'],
                      style: AppTheme.bodyStyle.copyWith(
                          color: isSelected
                              ? Colors.white70
                              : AppTheme.textSecondary)),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.white, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupCompositionStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('STEP 3', style: AppTheme.labelStyle.copyWith(color: AppTheme.primary)),
          const SizedBox(height: 8),
          Text('Build your group', style: AppTheme.headingStyle.copyWith(fontSize: 24)),
          const SizedBox(height: 8),
          Text('How many members and what mix?', style: AppTheme.bodyStyle),
          const SizedBox(height: 32),

          Text('GROUP SIZE', style: AppTheme.labelStyle),
          const SizedBox(height: 12),
          Row(
            children: [3, 4, 5, 6].map((size) => Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedSize = size;
                    _femaleCount = (size * 0.75).round();
                    _maleCount = size - _femaleCount;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: _selectedSize == size ? AppTheme.mainGradient : null,
                    color: _selectedSize == size ? null : AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text('$size',
                          style: GoogleFonts.poppins(
                              fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                      Text('members',
                          style: AppTheme.labelStyle.copyWith(fontSize: 10)),
                    ],
                  ),
                ),
              ),
            )).toList(),
          ),

          const SizedBox(height: 32),
          Text('GENDER MIX', style: AppTheme.labelStyle),
          const SizedBox(height: 12),
          _buildGenderSlider(),

          const SizedBox(height: 32),
          // Preview
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppTheme.cardGradient,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Text(
                  '${_groupController.text.toUpperCase()} — $_selectedSize members',
                  style: AppTheme.headingStyle,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildMemberPreview('👧', _femaleCount, 'Girls'),
                    const SizedBox(width: 24),
                    _buildMemberPreview('👦', _maleCount, 'Boys'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderSlider() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              const Text('👧', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text('$_femaleCount girls', style: AppTheme.bodyStyle.copyWith(color: AppTheme.primary)),
            ]),
            Row(children: [
              Text('$_maleCount boys', style: AppTheme.bodyStyle.copyWith(color: AppTheme.secondary)),
              const SizedBox(width: 8),
              const Text('👦', style: TextStyle(fontSize: 20)),
            ]),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: AppTheme.primary,
            inactiveTrackColor: AppTheme.secondary.withOpacity(0.5),
            thumbColor: Colors.white,
            overlayColor: AppTheme.primary.withOpacity(0.2),
          ),
          child: Slider(
            value: _femaleCount.toDouble(),
            min: 0,
            max: _selectedSize.toDouble(),
            divisions: _selectedSize,
            onChanged: (v) => setState(() {
              _femaleCount = v.round();
              _maleCount = _selectedSize - _femaleCount;
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildMemberPreview(String emoji, int count, String label) {
    return Column(
      children: [
        Row(
          children: List.generate(count, (_) => Padding(
            padding: const EdgeInsets.all(2),
            child: Text(emoji, style: const TextStyle(fontSize: 24)),
          )),
        ),
        const SizedBox(height: 4),
        Text(label, style: AppTheme.labelStyle),
      ],
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.labelStyle),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
          ),
          child: TextField(
            controller: controller,
            style: GoogleFonts.poppins(
              color: AppTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTheme.bodyStyle,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavButtons() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          if (_step > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _step--),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.primary),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Back', style: GoogleFonts.poppins(color: AppTheme.primary, fontWeight: FontWeight.w600)),
              ),
            ),
          if (_step > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Container(
              decoration: BoxDecoration(
                gradient: AppTheme.mainGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  _step == 2 ? 'Start Auditions! 🎤' : 'Next →',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onNext() {
    if (_step < 2) {
      setState(() => _step++);
    } else {
      final gameState = context.read<GameState>();
      gameState.completeSetup(
        agency: _agencyController.text.isEmpty ? 'Star Rising Agency' : _agencyController.text,
        group: _groupController.text.isEmpty ? 'BLOSSOM' : _groupController.text,
        style: _selectedStyle,
        size: _selectedSize,
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AuditionScreen()),
      );
    }
  }
}
