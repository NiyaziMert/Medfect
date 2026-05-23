import 'package:flutter/material.dart';
import '../models/drug.dart';
import '../models/user_profile.dart';
import '../services/api_service.dart';
import '../widgets/painters.dart';
import 'analysis_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _bgCtrl;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Drug> _allDrugs = [];
  List<Drug> _filteredDrugs = [];
  final List<Drug> _selectedDrugs = [];
  bool _isLoading = true;
  bool _isAnalyzing = false;
  String? _error;
  final TextEditingController _searchCtrl = TextEditingController();
  int _navIndex = 0; // 0=search, 1=profile
  final UserProfile _userProfilee = UserProfile();

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();
    _loadDrugs();
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDrugs() async {
    try {
      setState(() { _isLoading = true; _error = null; });
      final drugs = await ApiService.fetchDrugs();
      setState(() { _allDrugs = drugs; _filteredDrugs = []; _isLoading = false; });
    } catch (e) {
      setState(() { _isLoading = false; _error = e.toString(); });
    }
  }

  void _filterDrugs(String q) {
    if (q.isEmpty) { setState(() => _filteredDrugs = []); return; }
    final low = q.toLowerCase();
    setState(() {
      _filteredDrugs = _allDrugs.where((d) =>
          d.brandName.toLowerCase().contains(low) ||
          d.genericName.toLowerCase().contains(low) ||
          d.drugClass.toLowerCase().contains(low)).toList();
    });
  }

  void _toggleDrug(Drug drug) {
    setState(() {
      _selectedDrugs.contains(drug) ? _selectedDrugs.remove(drug) : _selectedDrugs.add(drug);
    });
  }

  Future<void> _runAnalysis() async {
    if (_selectedDrugs.isEmpty) return;
    setState(() => _isAnalyzing = true);
    try {
      final rxcuis = _selectedDrugs.map((d) => d.rxcui).toList();
      final response = await ApiService.analyzeInteractions(rxcuis);
      if (mounted) {
        setState(() => _isAnalyzing = false);
        Navigator.of(context).push(PageRouteBuilder(
          pageBuilder: (_, __, ___) => AnalysisScreen(
            response: response, selectedDrugs: _selectedDrugs, userProfile: _userProfilee,
          ),
          transitionsBuilder: (_, a, __, c) => SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
            child: c,
          ),
          transitionDuration: const Duration(milliseconds: 400),
        ));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: const Color(0xFFFF4D6A)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(),
      body: Stack(
        children: [
          // BG
          Container(decoration: const BoxDecoration(
            gradient: RadialGradient(center: Alignment(-0.5, -0.3), radius: 1.5,
              colors: [Color(0xFF0F1B35), Color(0xFF060B18)]),
          )),
          AnimatedBuilder(animation: _bgCtrl, builder: (ctx, _) => CustomPaint(
            size: MediaQuery.of(ctx).size, painter: FloatingParticlesPainter(_bgCtrl.value),
          )),
          SafeArea(
            child: Column(children: [
              _buildAppBar(),
              Expanded(child: _navIndex == 0 ? _buildDrugSearchBody() : ProfileScreen(profile: _userProfilee)),
            ]),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // === APP BAR ===
  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 16, 0),
      child: Row(children: [
        IconButton(
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 24),
        ),
        ShaderMask(
          shaderCallback: (b) => const LinearGradient(
            colors: [Color(0xFF00F5B0), Color(0xFF00C4E8)]).createShader(b),
          child: const Text('MEDFECT', style: TextStyle(
            fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 3, color: Colors.white)),
        ),
        const Spacer(),
      ]),
    );
  }

  // === DRAWER MENU ===
  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF0A1020),
      child: SafeArea(
        child: Column(children: [
          const SizedBox(height: 24),
          // Logo
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [Color(0xFF00F5B0), Color(0xFF00C4E8)]),
              boxShadow: [BoxShadow(color: const Color(0xFF00F5B0).withOpacity(0.3), blurRadius: 20)],
            ),
            child: const Icon(Icons.local_pharmacy_rounded, size: 28, color: Color(0xFF060B18)),
          ),
          const SizedBox(height: 12),
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(
              colors: [Color(0xFF00F5B0), Color(0xFF00C4E8)]).createShader(b),
            child: const Text('MEDFECT', style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 4, color: Colors.white)),
          ),
          Text('v1.0.0', style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.2))),
          const SizedBox(height: 32),
          Divider(color: Colors.white.withOpacity(0.06), height: 1),
          const SizedBox(height: 8),
          _drawerItem(Icons.search_rounded, 'İlaç Ara', 0),
          _drawerItem(Icons.person_rounded, 'Hasta Profilie', 1),
          _drawerItem(Icons.history_rounded, 'Geçmiş Analizler', -1, enabled: false),
          _drawerItem(Icons.settings_rounded, 'Ayarlar', -2, enabled: false),
          const Spacer(),
          Divider(color: Colors.white.withOpacity(0.06), height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Icon(Icons.lock_rounded, size: 14, color: const Color(0xFF8B5CF6).withOpacity(0.5)),
              const SizedBox(width: 8),
              Expanded(child: Text('KVKK & GDPR Uyumlu\nVeriler cihazınızda kalır',
                style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.2), height: 1.4))),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String label, int index, {bool enabled = true}) {
    final active = _navIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? () {
            setState(() => _navIndex = index);
            Navigator.pop(context);
          } : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: active ? const Color(0xFF00F5B0).withOpacity(0.08) : Colors.transparent,
            ),
            child: Row(children: [
              Icon(icon, size: 20,
                color: active ? const Color(0xFF00F5B0) : enabled ? Colors.white.withOpacity(0.35) : Colors.white.withOpacity(0.12)),
              const SizedBox(width: 14),
              Text(label, style: TextStyle(
                color: active ? const Color(0xFF00F5B0) : enabled ? Colors.white.withOpacity(0.6) : Colors.white.withOpacity(0.15),
                fontSize: 14, fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
              if (!enabled) ...[
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(6),
                    color: Colors.white.withOpacity(0.05)),
                  child: Text('Yakında', style: TextStyle(fontSize: 9, color: Colors.white.withOpacity(0.2))),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  // === BOTTOM NAV ===
  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A1020),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.04))),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _navItem(0, Icons.search_rounded, 'İlaç Ara'),
            _navItem(1, Icons.person_rounded, 'Profil'),
          ]),
        ),
      ),
    );
  }

  Widget _navItem(int idx, IconData icon, String label) {
    final active = _navIndex == idx;
    return GestureDetector(
      onTap: () => setState(() => _navIndex = idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: active ? const Color(0xFF00F5B0).withOpacity(0.08) : Colors.transparent,
        ),
        child: Row(children: [
          Icon(icon, size: 20, color: active ? const Color(0xFF00F5B0) : Colors.white.withOpacity(0.25)),
          if (active) ...[
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(
              color: Color(0xFF00F5B0), fontWeight: FontWeight.w700, fontSize: 12)),
          ],
        ]),
      ),
    );
  }

  // === DRUG SEARCH BODY ===
  Widget _buildDrugSearchBody() {
    return Column(children: [
      // Search bar
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: const Color(0xFF111A2E),
            border: Border.all(color: Colors.white.withOpacity(0.04)),
          ),
          child: TextField(
            controller: _searchCtrl,
            onChanged: _filterDrugs,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'İlaç adı, etken madde veya sınıf ara...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 13),
              prefixIcon: Icon(Icons.search, color: Colors.white.withOpacity(0.2), size: 20),
              suffixIcon: _searchCtrl.text.isNotEmpty ? IconButton(
                onPressed: () { _searchCtrl.clear(); _filterDrugs(''); },
                icon: Icon(Icons.close, color: Colors.white.withOpacity(0.2), size: 18),
              ) : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ),
      const SizedBox(height: 6),
      
      Expanded(
        child: _isLoading ? _loadingWidget()
            : _error != null ? _errorWidget()
            : _searchCtrl.text.isNotEmpty
                ? _buildSearchResults()
                : _buildSelectedDrugsView(),
      ),
    ]);
  }

  Widget _buildSearchResults() {
    if (_filteredDrugs.isEmpty) {
      return Center(child: Text('Sonuç yok', style: TextStyle(color: Colors.white.withOpacity(0.25))));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: _filteredDrugs.length,
      itemBuilder: (_, i) => _drugCard(_filteredDrugs[i]),
    );
  }

  Widget _buildSelectedDrugsView() {
    if (_selectedDrugs.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00F5B0).withOpacity(0.05),
              ),
              child: Icon(Icons.manage_search_rounded, size: 40, color: const Color(0xFF00F5B0).withOpacity(0.5)),
            ),
            const SizedBox(height: 16),
            Text('Sorgulamak istediğiniz ilaçları arayın', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14)),
          ]
        )
      );
    }
    
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Seçilen İlaçlar', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _selectedDrugs.length,
            itemBuilder: (_, i) {
              final d = _selectedDrugs[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF111A2E),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF00F5B0).withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00F5B0).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.medication_rounded, color: Color(0xFF00F5B0), size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(d.brandName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(d.genericName, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF4D6A)),
                      onPressed: () => _toggleDrug(d),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        // Big Animated Analyze Button
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: GestureDetector(
            onTap: _isAnalyzing ? null : _runAnalysis,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(colors: [Color(0xFF00F5B0), Color(0xFF00C4E8)]),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF00F5B0).withOpacity(0.3), blurRadius: 24, spreadRadius: 2, offset: const Offset(0, 8)),
                ],
              ),
              child: Center(
                child: _isAnalyzing
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, valueColor: AlwaysStoppedAnimation(Color(0xFF060B18))))
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.auto_awesome_rounded, color: Color(0xFF060B18), size: 24),
                          const SizedBox(width: 12),
                          Text('${_selectedDrugs.length} İLACI ANALİZ ET', style: const TextStyle(color: Color(0xFF060B18), fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _drugCard(Drug drug) {
    final sel = _selectedDrugs.contains(drug);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            _toggleDrug(drug);
            _searchCtrl.clear();
            _filterDrugs('');
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: sel ? const Color(0xFF00F5B0).withOpacity(0.06) : const Color(0xFF111A2E),
              border: Border.all(
                color: sel ? const Color(0xFF00F5B0).withOpacity(0.25) : Colors.white.withOpacity(0.03)),
            ),
            child: Row(children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: sel ? const Color(0xFF00F5B0).withOpacity(0.12) : const Color(0xFF1A2238),
                ),
                child: Icon(Icons.medication_rounded, size: 20,
                  color: sel ? const Color(0xFF00F5B0) : Colors.white.withOpacity(0.25)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(drug.brandName, style: TextStyle(
                  color: sel ? const Color(0xFF00F5B0) : Colors.white,
                  fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 2),
                Text(drug.genericName, style: TextStyle(
                  color: sel ? const Color(0xFF00F5B0).withOpacity(0.5) : Colors.white.withOpacity(0.35),
                  fontSize: 11)),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(5),
                    color: const Color(0xFF8B5CF6).withOpacity(0.08)),
                  child: Text(drug.drugClass, style: TextStyle(
                    color: const Color(0xFF8B5CF6).withOpacity(0.6), fontSize: 9, fontWeight: FontWeight.w500),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ])),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 26, height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: sel ? const Color(0xFF00F5B0) : Colors.transparent,
                  border: Border.all(
                    color: sel ? const Color(0xFF00F5B0) : Colors.white.withOpacity(0.12), width: 2),
                ),
                child: sel ? const Icon(Icons.check, size: 14, color: Color(0xFF060B18)) : null,
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _loadingWidget() => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    CircularProgressIndicator(strokeWidth: 2,
      valueColor: AlwaysStoppedAnimation(const Color(0xFF00F5B0).withOpacity(0.5))),
    const SizedBox(height: 12),
    Text('İlaç veri tabanı yükleniyor...', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13)),
  ]));

  Widget _errorWidget() => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.cloud_off_rounded, size: 48, color: const Color(0xFFFF4D6A).withOpacity(0.5)),
      const SizedBox(height: 12),
      const Text('Sunucuya Bağlanılamadı', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      Text('Backend API çalıştığından emin olun.', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12)),
      const SizedBox(height: 16),
      GestureDetector(onTap: _loadDrugs, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF00F5B0).withOpacity(0.25))),
        child: const Text('Tekrar Dene', style: TextStyle(color: Color(0xFF00F5B0), fontWeight: FontWeight.w600, fontSize: 13)),
      )),
    ]),
  ));
}
