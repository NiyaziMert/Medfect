class Interaction {
  final String drugARxCUI;
  final String drugBRxCUI;
  final String severity;
  final String mechanism;
  final String source;

  Interaction({
    required this.drugARxCUI,
    required this.drugBRxCUI,
    required this.severity,
    required this.mechanism,
    required this.source,
  });

  factory Interaction.fromJson(Map<String, dynamic> json) {
    return Interaction(
      drugARxCUI: json['drug_a_rxcui'] ?? '',
      drugBRxCUI: json['drug_b_rxcui'] ?? '',
      severity: json['severity'] ?? '',
      mechanism: json['mechanism'] ?? '',
      source: json['source'] ?? '',
    );
  }
}

class Contraindication {
  final String rxcui;
  final String condition;
  final String riskLevel;
  final String description;

  Contraindication({
    required this.rxcui,
    required this.condition,
    required this.riskLevel,
    required this.description,
  });

  factory Contraindication.fromJson(Map<String, dynamic> json) {
    return Contraindication(
      rxcui: json['rxcui'] ?? '',
      condition: json['condition'] ?? '',
      riskLevel: json['risk_level'] ?? '',
      description: json['description'] ?? '',
    );
  }
}

class AnalysisResponse {
  final List<Interaction> interactions;
  final List<Contraindication> contraindications;
  final String llmReport;
  final DateTime generatedAt;
  final List<String> dataSourceLogs;

  AnalysisResponse({
    required this.interactions,
    required this.contraindications,
    required this.llmReport,
    required this.generatedAt,
    required this.dataSourceLogs,
  });

  factory AnalysisResponse.fromJson(Map<String, dynamic> json) {
    return AnalysisResponse(
      interactions: (json['interactions'] as List<dynamic>?)
              ?.map((e) => Interaction.fromJson(e))
              .toList() ??
          [],
      contraindications: (json['contraindications'] as List<dynamic>?)
              ?.map((e) => Contraindication.fromJson(e))
              .toList() ??
          [],
      llmReport: json['llm_report'] ?? '',
      generatedAt: json['generated_at'] != null
          ? DateTime.parse(json['generated_at'])
          : DateTime.now(),
      dataSourceLogs: (json['data_source_logs'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  /// Maximum severity across ALL findings: interactions + contraindications + user profile
  String computeMaxSeverity(int drugCount, {List<String> userDiseases = const [], int userAge = 0, String kidneyFn = 'Normal', String liverFn = 'Normal'}) {
    // 1. Check drug-drug interactions (Major)
    for (var inter in interactions) {
      if (inter.severity == 'Major') return 'Major';
    }

    // 2. Check contraindications that MATCH the user's chronic diseases
    for (var contra in contraindications) {
      if (contra.riskLevel == 'Contraindicated' && userDiseases.contains(contra.condition)) {
        return 'Major'; // User HAS the disease AND the drug is contraindicated for it
      }
      if (contra.riskLevel == 'High Risk' && userDiseases.contains(contra.condition)) {
        return 'Moderate';
      }
    }

    // 3. Organ function warnings matching contraindication conditions
    if (kidneyFn != 'Normal') {
      for (var contra in contraindications) {
        if (contra.condition.contains('Renal')) {
          if (contra.riskLevel == 'Contraindicated' || kidneyFn.contains('Impairment')) return 'Major';
          return 'Moderate';
        }
      }
    }
    if (liverFn != 'Normal') {
      for (var contra in contraindications) {
        if (contra.condition.contains('Hepatic')) {
          if (contra.riskLevel == 'Contraindicated' || liverFn.contains('Impairment')) return 'Major';
          return 'Moderate';
        }
      }
    }

    // 4. Age-based risk
    if (userAge >= 65 && drugCount >= 3) return 'Moderate';

    // 8. Check drug-drug interactions (Moderate level)
    for (var inter in interactions) {
      if (inter.severity == 'Moderate') return 'Moderate';
    }

    // 9. Polypharmacy warning: 5+ concurrent drugs is inherently risky
    if (drugCount >= 5) return 'Moderate';

    // 10. If there are ANY contraindications at all (even "Monitor"), flag it
    if (contraindications.isNotEmpty) return 'Minor';

    // 11. If there are ANY interactions at all, flag it
    if (interactions.isNotEmpty) return 'Minor';

    return 'Safe';
  }
}

