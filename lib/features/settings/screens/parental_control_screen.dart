import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/glass_card.dart';

class ParentalControlScreen extends StatefulWidget {
  const ParentalControlScreen({super.key});

  @override
  State<ParentalControlScreen> createState() => _ParentalControlScreenState();
}

class _ParentalControlScreenState extends State<ParentalControlScreen> {
  bool _isLocked = false;
  bool _isAuthenticated = false;
  String _enteredPin = '';
  String _storedPin = '1234'; // Default PIN
  bool _isSettingNewPin = false;
  String _newPin = '';
  String _confirmPin = '';

  // Content restrictions
  String _maxRating = 'PG-13';
  bool _blockViolence = false;
  bool _blockLanguage = false;
  bool _blockMatureThemes = false;
  bool _restrictSearch = false;

  final List<String> _ratings = ['G', 'PG', 'PG-13', 'R', 'NC-17'];

  void _handlePinInput(String digit) {
    if (_isSettingNewPin) {
      if (_newPin.length < 4) {
        setState(() => _newPin += digit);
        if (_newPin.length == 4) {
          // Wait for confirm
        }
      } else if (_confirmPin.length < 4) {
        setState(() => _confirmPin += digit);
        if (_confirmPin.length == 4) {
          if (_newPin == _confirmPin) {
            setState(() {
              _storedPin = _newPin;
              _isSettingNewPin = false;
              _newPin = '';
              _confirmPin = '';
            });
            _showSnackBar('PIN actualizado correctamente', Icons.check_circle_outline);
          } else {
            setState(() {
              _confirmPin = '';
              _newPin = '';
            });
            _showSnackBar('Los PINs no coinciden, intenta de nuevo', Icons.error_outline);
          }
        }
      }
    } else {
      setState(() => _enteredPin += digit);
      if (_enteredPin.length == 4) {
        if (_enteredPin == _storedPin) {
          setState(() {
            _isAuthenticated = true;
            _enteredPin = '';
          });
        } else {
          setState(() => _enteredPin = '');
          _showSnackBar('PIN incorrecto', Icons.lock_outline);
        }
      }
    }
  }

  void _handlePinBackspace() {
    if (_isSettingNewPin) {
      if (_confirmPin.isNotEmpty) {
        setState(() => _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1));
      } else if (_newPin.isNotEmpty) {
        setState(() => _newPin = _newPin.substring(0, _newPin.length - 1));
      }
    } else {
      if (_enteredPin.isNotEmpty) {
        setState(() => _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1));
      }
    }
  }

  void _showSnackBar(String message, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(message),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            const Icon(Icons.shield_outlined, color: AppColors.accent, size: 22),
            const SizedBox(width: 10),
            const Text(
              'Control Parental',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
      body: !_isAuthenticated ? _buildPinEntry() : _buildSettings(),
    );
  }

  Widget _buildPinEntry() {
    String currentPin;
    String title;
    String subtitle;

    if (_isSettingNewPin) {
      if (_newPin.length < 4) {
        currentPin = _newPin;
        title = 'Nuevo PIN';
        subtitle = 'Ingresa un PIN de 4 dígitos';
      } else {
        currentPin = _confirmPin;
        title = 'Confirmar PIN';
        subtitle = 'Repite el PIN para confirmar';
      }
    } else {
      currentPin = _enteredPin;
      title = 'Control Parental';
      subtitle = 'Ingresa tu PIN para acceder';
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.accent.withOpacity(0.2),
                    AppColors.primary.withOpacity(0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_outline,
                color: AppColors.accent,
                size: 48,
              ),
            ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ).animate().fadeIn(delay: 100.ms),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 14,
              ),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 32),

            // PIN dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                final filled = index < currentPin.length;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  width: filled ? 18 : 16,
                  height: filled ? 18 : 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled ? AppColors.primary : Colors.transparent,
                    border: Border.all(
                      color: filled ? AppColors.primary : Colors.white30,
                      width: 2,
                    ),
                    boxShadow: filled
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.5),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                );
              }),
            ),
            const SizedBox(height: 40),

            // Number pad
            _buildNumberPad(),
            const SizedBox(height: 16),

            if (!_isSettingNewPin) ...[
              TextButton(
                onPressed: () {
                  _showSnackBar('PIN predeterminado: 1234', Icons.info_outline);
                },
                child: Text(
                  '¿Olvidaste tu PIN?',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNumberPad() {
    return Column(
      children: [
        for (int row = 0; row < 4; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (row < 3)
                  for (int col = 0; col < 3; col++)
                    _buildNumKey('${row * 3 + col + 1}')
                else ...[
                  _buildNumKey('', icon: Icons.fingerprint, onTap: () {}),
                  _buildNumKey('0'),
                  _buildNumKey('', icon: Icons.backspace_outlined, onTap: _handlePinBackspace),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildNumKey(String digit, {IconData? icon, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ?? (digit.isNotEmpty ? () => _handlePinInput(digit) : null),
          borderRadius: BorderRadius.circular(40),
          splashColor: AppColors.primary.withOpacity(0.3),
          highlightColor: AppColors.primary.withOpacity(0.1),
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.05),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            alignment: Alignment.center,
            child: icon != null
                ? Icon(icon, color: Colors.white60, size: 24)
                : Text(
                    digit,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettings() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Lock toggle card
        GlassCard(
          padding: const EdgeInsets.all(20),
          blur: 20,
          opacity: 0.05,
          borderRadius: BorderRadius.circular(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (_isLocked ? AppColors.primary : Colors.green).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _isLocked ? Icons.lock_outline : Icons.lock_open,
                  color: _isLocked ? AppColors.primary : Colors.green,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Control Parental',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isLocked ? 'Activo — El contenido está restringido' : 'Desactivado — Sin restricciones',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _isLocked,
                onChanged: (val) => setState(() => _isLocked = val),
                activeColor: AppColors.primary,
                activeTrackColor: AppColors.primary.withOpacity(0.3),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05),
        const SizedBox(height: 24),

        // Rating restriction
        _buildSectionTitle('Clasificación Máxima', Icons.movie_filter_outlined),
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.all(16),
          blur: 15,
          opacity: 0.04,
          borderRadius: BorderRadius.circular(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: _ratings.map((rating) {
              final isSelected = rating == _maxRating;
              return GestureDetector(
                onTap: _isLocked
                    ? () => setState(() => _maxRating = rating)
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : Colors.white.withOpacity(_isLocked ? 0.05 : 0.02),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.white.withOpacity(0.1),
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.4),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    rating,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : Colors.white.withOpacity(_isLocked ? 0.6 : 0.3),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ).animate().fadeIn(delay: 100.ms, duration: 300.ms).slideY(begin: 0.05),
        const SizedBox(height: 24),

        // Content Filters
        _buildSectionTitle('Filtros de Contenido', Icons.filter_list_outlined),
        const SizedBox(height: 12),
        _buildFilterTile(
          title: 'Violencia explícita',
          subtitle: 'Ocultar escenas de violencia gráfica',
          icon: Icons.warning_amber_outlined,
          value: _blockViolence,
          onChanged: _isLocked ? (val) => setState(() => _blockViolence = val) : null,
          delay: 150,
        ),
        _buildFilterTile(
          title: 'Lenguaje fuerte',
          subtitle: 'Filtrar contenido con lenguaje inapropiado',
          icon: Icons.speaker_notes_off_outlined,
          value: _blockLanguage,
          onChanged: _isLocked ? (val) => setState(() => _blockLanguage = val) : null,
          delay: 200,
        ),
        _buildFilterTile(
          title: 'Temas maduros',
          subtitle: 'Bloquear contenido con temas para adultos',
          icon: Icons.no_adult_content,
          value: _blockMatureThemes,
          onChanged: _isLocked ? (val) => setState(() => _blockMatureThemes = val) : null,
          delay: 250,
        ),
        _buildFilterTile(
          title: 'Restringir búsqueda',
          subtitle: 'Limitar resultados en la búsqueda',
          icon: Icons.search_off_outlined,
          value: _restrictSearch,
          onChanged: _isLocked ? (val) => setState(() => _restrictSearch = val) : null,
          delay: 300,
        ),
        const SizedBox(height: 24),

        // Change PIN
        _buildSectionTitle('Seguridad', Icons.security_outlined),
        const SizedBox(height: 12),
        GlassCard(
          borderRadius: BorderRadius.circular(16),
          blur: 15,
          opacity: 0.04,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.pin_outlined, color: AppColors.accent, size: 22),
            ),
            title: const Text(
              'Cambiar PIN',
              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              'Actualizar el PIN de control parental',
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.white30),
            onTap: () {
              setState(() {
                _isAuthenticated = false;
                _isSettingNewPin = true;
                _newPin = '';
                _confirmPin = '';
              });
            },
          ),
        ).animate().fadeIn(delay: 350.ms, duration: 300.ms).slideY(begin: 0.05),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.accent, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.accent,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool>? onChanged,
    int delay = 0,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        borderRadius: BorderRadius.circular(14),
        blur: 15,
        opacity: 0.04,
        child: SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          secondary: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (value ? AppColors.primary : Colors.white).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: value ? AppColors.primary : Colors.white38, size: 20),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(onChanged != null ? 1.0 : 0.4),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withOpacity(onChanged != null ? 0.5 : 0.25),
              fontSize: 11,
            ),
          ),
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.primary,
          activeTrackColor: AppColors.primary.withOpacity(0.3),
          inactiveThumbColor: Colors.grey.shade700,
          inactiveTrackColor: Colors.white10,
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay), duration: 300.ms).slideY(begin: 0.03);
  }
}
