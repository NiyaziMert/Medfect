import 'package:flutter/material.dart';
import '../models/user_profile.dart';

class ProfileScreen extends StatefulWidget {
  final UserProfile profile;

  const ProfileScreen({super.key, required this.profile});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _weightController;
  late TextEditingController _diseaseSearchController;
  String _diseaseSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _ageController = TextEditingController(
      text: widget.profile.age > 0 ? widget.profile.age.toString() : '',
    );
    _weightController = TextEditingController(
      text: widget.profile.weight > 0 ? widget.profile.weight.toString() : '',
    );
    _diseaseSearchController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _diseaseSearchController.dispose();
    super.dispose();
  }

  void _save() {
    widget.profile.name = _nameController.text;
    widget.profile.age = int.tryParse(_ageController.text) ?? 0;
    widget.profile.weight = double.tryParse(_weightController.text) ?? 0;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.lock_rounded, color: Color(0xFF00E5A0), size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Profile saved to your device. This data is never sent to the server.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF151C30),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00E5A0), Color(0xFF7B61FF)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E5A0).withOpacity(0.2),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: const Icon(Icons.person_rounded,
                    color: Color(0xFF0A0E1A), size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hasta Profilie',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.lock_rounded,
                            size: 12,
                            color: const Color(0xFF00E5A0).withOpacity(0.5)),
                        const SizedBox(width: 4),
                        Text(
                          'Yalnızca cihazınızda saklanır',
                          style: TextStyle(
                            color: const Color(0xFF00E5A0).withOpacity(0.5),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // KVKK Notice
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: const Color(0xFF7B61FF).withOpacity(0.06),
              border: Border.all(
                color: const Color(0xFF7B61FF).withOpacity(0.15),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.shield_rounded,
                    size: 20,
                    color: const Color(0xFF7B61FF).withOpacity(0.6)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'KVKK Madde 6 uyarınca sağlık verileriniz özel nitelikli kişisel veridir. '
                    'Bu bilgiler yalnızca cihaz üstü klinik sentez için kullanılır ve '
                    'hiçbir sunucuya iletilmez.',
                    style: TextStyle(
                      color: const Color(0xFF7B61FF).withOpacity(0.6),
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Demografik Bilgiler
          _sectionTitle('Demografik Bilgiler'),
          const SizedBox(height: 12),

          _buildTextField(
            controller: _nameController,
            label: 'Ad Soyad',
            icon: Icons.badge_rounded,
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _ageController,
                  label: 'Yaş',
                  icon: Icons.cake_rounded,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: _weightController,
                  label: 'Kilo (kg)',
                  icon: Icons.monitor_weight_rounded,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Cinsiyet selection
          _buildDropdown(
            label: 'Cinsiyet',
            icon: Icons.wc_rounded,
            value: widget.profile.gender.isEmpty ? null : widget.profile.gender,
            items: UserProfile.genderOptions,
            onChanged: (v) => setState(() => widget.profile.gender = v ?? ''),
          ),

          const SizedBox(height: 28),

          // Organ Fonksiyonları
          _sectionTitle('Organ Fonksiyonları'),
          const SizedBox(height: 12),

          _buildDropdown(
            label: 'Böbrek Fonksiyonu',
            icon: Icons.water_drop_rounded,
            value: widget.profile.kidneyFunction,
            items: UserProfile.organFunctionLevels,
            onChanged: (v) =>
                setState(() => widget.profile.kidneyFunction = v ?? 'Normal'),
          ),
          const SizedBox(height: 12),

          _buildDropdown(
            label: 'Karaciğer Fonksiyonu',
            icon: Icons.biotech_rounded,
            value: widget.profile.liverFunction,
            items: UserProfile.organFunctionLevels,
            onChanged: (v) =>
                setState(() => widget.profile.liverFunction = v ?? 'Normal'),
          ),

          const SizedBox(height: 28),

          // Kronik Hastalıklar
          _sectionTitle('Kronik Hastalıklar'),
          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.profile.chronicDiseases.map((disease) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFFFF4D6A).withOpacity(0.1),
                  border: Border.all(
                    color: const Color(0xFFFF4D6A).withOpacity(0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(right: 6),
                      child: Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFFFF4D6A)),
                    ),
                    Flexible(
                      child: Text(
                        disease,
                        style: const TextStyle(
                          color: Color(0xFFFF4D6A),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          widget.profile.chronicDiseases.remove(disease);
                        });
                      },
                      child: Icon(Icons.close, size: 16, color: const Color(0xFFFF4D6A).withOpacity(0.8)),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 12),

          // Search Box for Diseases
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF151C30),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: TextField(
              controller: _diseaseSearchController,
              onChanged: (value) {
                setState(() {
                  _diseaseSearchQuery = value.toLowerCase();
                });
              },
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Kronik hastalık ara...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                prefixIcon: Icon(Icons.search, color: Colors.white.withOpacity(0.4)),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),

          // Search Results
          if (_diseaseSearchQuery.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8),
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: const Color(0xFF151C30),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: UserProfile.availableDiseases
                    .where((d) => d.toLowerCase().contains(_diseaseSearchQuery) && !widget.profile.chronicDiseases.contains(d))
                    .take(15)
                    .map((disease) => ListTile(
                          title: Text(disease, style: const TextStyle(color: Colors.white, fontSize: 13)),
                          trailing: const Icon(Icons.add_circle_outline, color: Color(0xFF00E5A0), size: 20),
                          onTap: () {
                            setState(() {
                              widget.profile.chronicDiseases.add(disease);
                              _diseaseSearchQuery = '';
                              _diseaseSearchController.clear();
                              FocusScope.of(context).unfocus();
                            });
                          },
                        ))
                    .toList(),
              ),
            ),

          const SizedBox(height: 28),

          // Alerjiler
          _sectionTitle('Alerjiler'),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: const Color(0xFF151C30),
              border: Border.all(color: Colors.white.withOpacity(0.04)),
            ),
            child: Column(
              children: [
                ...widget.profile.allergies.map(
                  (allergy) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            size: 16,
                            color: const Color(0xFFFFAA33).withOpacity(0.6)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            allergy,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              widget.profile.allergies.remove(allergy);
                            });
                          },
                          child: Icon(Icons.close,
                              size: 16,
                              color: Colors.white.withOpacity(0.3)),
                        ),
                      ],
                    ),
                  ),
                ),
                // Ekle allergy button
                GestureDetector(
                  onTap: () => _showEkleAllergyDialog(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.08),
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_rounded,
                            size: 18,
                            color: Colors.white.withOpacity(0.3)),
                        const SizedBox(width: 6),
                        Text(
                          'Alerji Ekle',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.3),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Save button
          GestureDetector(
            onTap: _save,
            child: Container(
              width: double.infinity,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF00E5A0), Color(0xFF00B4D8)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00E5A0).withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.save_rounded, color: Color(0xFF0A0E1A), size: 20),
                    SizedBox(width: 10),
                    Text(
                      'Profili Kaydete',
                      style: TextStyle(
                        color: Color(0xFF0A0E1A),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: const LinearGradient(
              colors: [Color(0xFF00E5A0), Color(0xFF00B4D8)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(0xFF151C30),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Colors.white.withOpacity(0.3),
            fontSize: 13,
          ),
          prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.2), size: 20),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(0xFF151C30),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.2), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                hint: Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 13,
                  ),
                ),
                dropdownColor: const Color(0xFF1A2238),
                icon: Icon(Icons.expand_more_rounded,
                    color: Colors.white.withOpacity(0.3)),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                isExpanded: true,
                items: items
                    .map((item) => DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        ))
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEkleAllergyDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151C30),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Alerji Ekle',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Örn: Penisilin, Aspirin...',
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
            filled: true,
            fillColor: const Color(0xFF1A2238),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'İptal',
              style: TextStyle(color: Colors.white.withOpacity(0.4)),
            ),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() {
                  widget.profile.allergies.add(controller.text);
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text(
              'Ekle',
              style: TextStyle(color: Color(0xFF00E5A0)),
            ),
          ),
        ],
      ),
    );
  }
}
