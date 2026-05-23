import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../models/drug.dart';
import '../models/user_profile.dart';
import '../models/analysis_response.dart';
import '../widgets/painters.dart';

class AnalysisScreen extends StatefulWidget {
  final AnalysisResponse response;
  final List<Drug> selectedDrugs;
  final UserProfile userProfile;

  const AnalysisScreen({
    super.key,
    required this.response,
    required this.selectedDrugs,
    required this.userProfile,
  });

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _entryController;
  int _currentTab = 0; // 0=Rapor, 1=Etkileşimler, 2=Kontrendikasyonlar, 3=Logs

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  /// Computed severity that considers interactions + contraindications + drug count + USER PROFILE
  String get _computedSeverity =>
      widget.response.computeMaxSeverity(
        widget.selectedDrugs.length,
        userDiseases: widget.userProfile.chronicDiseases,
        userAge: widget.userProfile.age,
        kidneyFn: widget.userProfile.kidneyFunction,
        liverFn: widget.userProfile.liverFunction,
      );

  Color get _severityColor {
    switch (_computedSeverity) {
      case 'Major':
        return const Color(0xFFFF4D6A);
      case 'Moderate':
        return const Color(0xFFFFAA33);
      case 'Minor':
        return const Color(0xFF00B4D8);
      default:
        return const Color(0xFF00E5A0);
    }
  }

  String get _severityLabel {
    switch (_computedSeverity) {
      case 'Major':
        return 'KRİTİK UYARI';
      case 'Moderate':
        return 'DİKKAT';
      case 'Minor':
        return 'İZLEM GEREKLİ';
      default:
        return 'GÜVENLİ';
    }
  }

  IconData get _severityIcon {
    switch (_computedSeverity) {
      case 'Major':
        return Icons.dangerous_rounded;
      case 'Moderate':
        return Icons.warning_amber_rounded;
      case 'Minor':
        return Icons.info_rounded;
      default:
        return Icons.check_circle_rounded;
    }
  }

  /// ON-DEVICE clinical synthesis: cross-reference server response with local profile
  List<String> _onDeviceSynthesis() {
    final alerts = <String>[];
    final profile = widget.userProfile;

    // === POLYPHARMACY CHECK (before profile completeness) ===
    final drugCount = widget.selectedDrugs.length;
    if (drugCount >= 10) {
      alerts.add(
          '🛑 KRİTİK POLİFARMASİ UYARISI: Aynı anda $drugCount ilaç kullanımı tespit edildi. '
          'Bu düzeyde çoklu ilaç kullanımı advers reaksiyon riskini katlanarak artırır. '
          'Klinik eczacı konsültasyonu şiddetle önerilir.');
    } else if (drugCount >= 5) {
      alerts.add(
          '⚠️ POLİFARMASİ UYARISI: Aynı anda $drugCount ilaç kullanımı tespit edildi. '
          '5 ve üzeri eş zamanlı ilaç kullanımı beklenmedik etkileşim riskini artırır. '
          'Hekim gözetiminde düzenli ilaç gözden geçirmesi önerilir.');
    }

    // === DUPLICATE DRUG CLASS CHECK ===
    final classCount = <String, List<String>>{};
    for (var drug in widget.selectedDrugs) {
      classCount.putIfAbsent(drug.drugClass, () => []).add(drug.brandName);
    }
    for (var entry in classCount.entries) {
      if (entry.value.length >= 2) {
        alerts.add(
            '⚠️ AYNI SINIF UYARISI: ${entry.value.join(", ")} ilaçları aynı farmakolojik sınıfa '
            '(${entry.key}) aittir. Eş zamanlı kullanım advers etki riskini artırır.');
      }
    }

    // === AGE RESTRICTION CHECK ===
    if (profile.age > 0) {
      for (var drug in widget.selectedDrugs) {
        if (drug.minAge > 0 && profile.age < drug.minAge) {
          alerts.add(
              '🛑 YAŞ KISITLAMASI: ${drug.brandName} (${drug.genericName}) '
              'is not suitable for patients under ${drug.minAge} years of age. '
              'Profilinizdeki yaş: ${profile.age}. Pediatrik alternatif değerlendirilmelidir.');
        }
      }
    }

    if (!profile.isComplete) {
      alerts.add(
          '⚠️ Profil bilgileriniz eksik. Kişiselleştirilmiş analiz için lütfen profilinizi doldurun.');
      return alerts;
    }

    // Cross-reference contraindications with user's chronic diseases
    for (var contra in widget.response.contraindications) {
      if (profile.chronicDiseases.contains(contra.condition)) {
        final drugName = widget.selectedDrugs
            .where((d) => d.rxcui == contra.rxcui)
            .map((d) => d.brandName)
            .firstOrNull;
        alerts.add(
            '🛑 KİŞİSEL ALARM: Profilinizde kayıtlı "${contra.condition}" hastalığı ile '
            '${drugName ?? "bu ilaç"} arasında ${contra.riskLevel} düzeyinde kontrendikasyon tespit edildi. '
            '${contra.description}');
      }
    }

    // Yaş-based warnings
    if (profile.age >= 65) {
      for (var drug in widget.selectedDrugs) {
        if (drug.drugClass.contains('Benzodiazepine') ||
            drug.drugClass.contains('Opioid') ||
            drug.drugClass.contains('NSAID') ||
            drug.drugClass.contains('Antihistamine')) {
          alerts.add(
              '⚠️ YAŞ UYARISI: ${profile.age} yaşındaki hastalarda ${drug.brandName} '
              '(${drug.drugClass}) kullanımı düşme, kognitif bozukluk ve organ hasarı riskini artırır.');
        }
      }
    }

    // Kidney function warnings
    if (profile.kidneyFunction != 'Normal') {
      for (var contra in widget.response.contraindications) {
        if (contra.condition.contains('Renal')) {
          final drugName = widget.selectedDrugs
              .where((d) => d.rxcui == contra.rxcui)
              .map((d) => d.brandName)
              .firstOrNull;
          alerts.add(
              '🟡 BÖBREK FONKSİYONU: ${profile.kidneyFunction} düzeyinde böbrek fonksiyonu ile '
              '${drugName ?? "bu ilaç"} kullanımı risk taşımaktadır. Doz ayarlaması gerekebilir.');
        }
      }
    }

    // Liver function warnings
    if (profile.liverFunction != 'Normal') {
      for (var contra in widget.response.contraindications) {
        if (contra.condition.contains('Hepatic')) {
          final drugName = widget.selectedDrugs
              .where((d) => d.rxcui == contra.rxcui)
              .map((d) => d.brandName)
              .firstOrNull;
          alerts.add(
              '🟡 KARACİĞER FONKSİYONU: ${profile.liverFunction} düzeyinde karaciğer fonksiyonu ile '
              '${drugName ?? "bu ilaç"} metabolizması bozulabilir.');
        }
      }
    }

    if (alerts.isEmpty) {
      alerts.add(
          '✅ Profilinize göre ek bir kişiselleştirilmiş uyarı bulunmamaktadır.');
    }

    return alerts;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF050A15), Color(0xFF0A0E1A)],
              ),
            ),
          ),

          AnimatedBuilder(
            animation: _bgController,
            builder: (context, child) => CustomPaint(
              size: MediaQuery.of(context).size,
              painter: ECGWaveformPainter(_bgController.value),
            ),
          ),

          SafeArea(
            child: FadeTransition(
              opacity: CurvedAnimation(
                parent: _entryController,
                curve: Curves.easeOut,
              ),
              child: Column(
                children: [
                  _buildHeader(),
                  _buildSeverityBanner(),
                  _buildTabBar(),
                  Expanded(child: _buildTabContent()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 4),
          const Expanded(
            child: Text(
              'Klinik Analiz Raporu',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xFF7B61FF).withOpacity(0.15),
            ),
            child: Text(
              'Llama 3.2',
              style: TextStyle(
                color: const Color(0xFF7B61FF).withOpacity(0.8),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeverityBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            _severityColor.withOpacity(0.15),
            _severityColor.withOpacity(0.05),
          ],
        ),
        border: Border.all(
          color: _severityColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _severityColor.withOpacity(0.15),
            ),
            child: Icon(_severityIcon, color: _severityColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _severityLabel,
                  style: TextStyle(
                    color: _severityColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.response.interactions.length} etkileşim, ${widget.response.contraindications.length} kontrendikasyon',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    final tabs = ['Rapor', 'Etkileşim', 'Kontrend.', 'Cihaz Üstü', 'Log'];
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final isActive = _currentTab == index;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _currentTab = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: isActive
                      ? const Color(0xFF00E5A0).withOpacity(0.12)
                      : const Color(0xFF151C30),
                  border: Border.all(
                    color: isActive
                        ? const Color(0xFF00E5A0).withOpacity(0.3)
                        : Colors.white.withOpacity(0.04),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    color: isActive
                        ? const Color(0xFF00E5A0)
                        : Colors.white.withOpacity(0.4),
                    fontSize: 12,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_currentTab) {
      case 0:
        return _buildReportTab();
      case 1:
        return _buildInteractionsTab();
      case 2:
        return _buildContraindicationsTab();
      case 3:
        return _buildOnDeviceSynthesisTab();
      case 4:
        return _buildLogsTab();
      default:
        return const SizedBox();
    }
  }

  Widget _buildReportTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF151C30),
          border: Border.all(color: Colors.white.withOpacity(0.04)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Markdown(
            data: widget.response.llmReport,
            styleSheet: MarkdownStyleSheet(
              p: TextStyle(
                color: Colors.white.withOpacity(0.75),
                fontSize: 14,
                height: 1.6,
              ),
              h1: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
              h2: const TextStyle(
                color: Color(0xFF00E5A0),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
              h3: const TextStyle(
                color: Color(0xFF00B4D8),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
              strong: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
              em: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontStyle: FontStyle.italic,
              ),
              blockquote: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 14,
              ),
              blockquoteDecoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: _severityColor.withOpacity(0.5),
                    width: 3,
                  ),
                ),
              ),
              listBullet: const TextStyle(color: Color(0xFF00E5A0)),
              horizontalRuleDecoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                ),
              ),
            ),
            padding: const EdgeInsets.all(20),
          ),
        ),
      ),
    );
  }

  Widget _buildInteractionsTab() {
    final interactions = widget.response.interactions;
    if (interactions.isEmpty) {
      return _buildEmptyState(
        icon: Icons.check_circle_outline_rounded,
        title: 'Etkileşim Bulunamadı',
        subtitle: 'Seçilen ilaçlar arasında bilinen bir etkileşim yok.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: interactions.length,
      itemBuilder: (context, index) {
        final inter = interactions[index];
        final drugA = widget.selectedDrugs
            .where((d) => d.rxcui == inter.drugARxCUI)
            .firstOrNull;
        final drugB = widget.selectedDrugs
            .where((d) => d.rxcui == inter.drugBRxCUI)
            .firstOrNull;

        final isMajor = inter.severity == 'Major';
        final color = isMajor ? const Color(0xFFFF4D6A) : const Color(0xFFFFAA33);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: const Color(0xFF151C30),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: color.withOpacity(0.15),
                      ),
                      child: Text(
                        inter.severity.toUpperCase(),
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      inter.source,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.25),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Drug names
                Row(
                  children: [
                    _drugPill(drugA?.brandName ?? 'RxCUI: ${inter.drugARxCUI}'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.sync_alt_rounded,
                          color: color.withOpacity(0.5), size: 18),
                    ),
                    _drugPill(drugB?.brandName ?? 'RxCUI: ${inter.drugBRxCUI}'),
                  ],
                ),
                const SizedBox(height: 12),

                // Mechanism
                Text(
                  inter.mechanism,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _drugPill(String name) {
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: const Color(0xFF1A2238),
        ),
        child: Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildContraindicationsTab() {
    final contras = widget.response.contraindications;
    if (contras.isEmpty) {
      return _buildEmptyState(
        icon: Icons.check_circle_outline_rounded,
        title: 'Kontrendikasyon Bulunamadı',
        subtitle: 'Seçilen ilaçlar için bilinen bir kontrendikasyon yok.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: contras.length,
      itemBuilder: (context, index) {
        final contra = contras[index];
        final drug = widget.selectedDrugs
            .where((d) => d.rxcui == contra.rxcui)
            .firstOrNull;

        final isContra = contra.riskLevel == 'Contraindicated';
        final isHigh = contra.riskLevel == 'High Risk';
        final color = isContra
            ? const Color(0xFFFF4D6A)
            : isHigh
                ? const Color(0xFFFFAA33)
                : const Color(0xFF00B4D8);

        // Check if user has this condition
        final userHasCondition =
            widget.userProfile.chronicDiseases.contains(contra.condition);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: const Color(0xFF151C30),
              border: Border.all(
                color: userHasCondition
                    ? const Color(0xFFFF4D6A).withOpacity(0.5)
                    : color.withOpacity(0.15),
                width: userHasCondition ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: color.withOpacity(0.15),
                      ),
                      child: Text(
                        contra.riskLevel.toUpperCase(),
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    if (userHasCondition) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: const Color(0xFFFF4D6A).withOpacity(0.15),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person_rounded,
                                size: 12, color: Color(0xFFFF4D6A)),
                            SizedBox(width: 4),
                            Text(
                              'PROFİLİNİZDE MEVCUT',
                              style: TextStyle(
                                color: Color(0xFFFF4D6A),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),

                // Drug + Condition
                Row(
                  children: [
                    Icon(Icons.medication_rounded,
                        size: 16, color: Colors.white.withOpacity(0.4)),
                    const SizedBox(width: 6),
                    Text(
                      drug?.brandName ?? 'RxCUI: ${contra.rxcui}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded,
                        size: 14, color: color.withOpacity(0.5)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          color: color.withOpacity(0.1),
                        ),
                        child: Text(
                          contra.condition,
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Text(
                  contra.description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.55),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOnDeviceSynthesisTab() {
    final alerts = _onDeviceSynthesis();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Privacy notice
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xFF7B61FF).withOpacity(0.08),
            border: Border.all(
              color: const Color(0xFF7B61FF).withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.lock_rounded,
                  color: const Color(0xFF7B61FF).withOpacity(0.7), size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Bu sentez tamamen cihazınızda üretilmiştir. Hiçbir kişisel veri sunucuya gönderilmemiştir.',
                  style: TextStyle(
                    color: const Color(0xFF7B61FF).withOpacity(0.7),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Alerts
        ...alerts.map((alert) {
          final isRed = alert.startsWith('🛑');
          final isYellow = alert.startsWith('⚠️') || alert.startsWith('🟡');
          final isGreen = alert.startsWith('✅');

          final color = isRed
              ? const Color(0xFFFF4D6A)
              : isYellow
                  ? const Color(0xFFFFAA33)
                  : isGreen
                      ? const Color(0xFF00E5A0)
                      : Colors.white;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: color.withOpacity(0.06),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Text(
                alert,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.75),
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLogsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.response.dataSourceLogs.length,
      itemBuilder: (context, index) {
        final log = widget.response.dataSourceLogs[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xFF151C30),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: const Color(0xFF00E5A0).withOpacity(0.4),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    log,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 11,
                      fontFamily: 'monospace',
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: const Color(0xFF00E5A0).withOpacity(0.4)),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
