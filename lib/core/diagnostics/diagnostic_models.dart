enum DiagnosticSeverity { info, warning, error }

class DiagnosticItem {
  final String key;
  final bool passed;
  final DiagnosticSeverity severity;
  final String message;
  final String? details;
  final String? suggestedFix;

  const DiagnosticItem({
    required this.key,
    required this.passed,
    required this.severity,
    required this.message,
    this.details,
    this.suggestedFix,
  });
}

class LocalizationDiagnosticResult {
  final DateTime timestamp;
  final List<DiagnosticItem> items;
  final String summary;
  final String rootCause;
  final String solutionSnippet;
  final List<String> references;
  final List<String> verificationSteps;

  const LocalizationDiagnosticResult({
    required this.timestamp,
    required this.items,
    required this.summary,
    required this.rootCause,
    required this.solutionSnippet,
    required this.references,
    required this.verificationSteps,
  });

  bool get hasErrors =>
      items.any((e) => !e.passed && e.severity == DiagnosticSeverity.error);
  bool get hasWarnings =>
      items.any((e) => !e.passed && e.severity == DiagnosticSeverity.warning);
}
