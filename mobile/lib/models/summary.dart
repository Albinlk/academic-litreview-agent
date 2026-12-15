class Summary {
  const Summary({
    required this.summary,
    required this.problem,
    required this.method,
    required this.result,
    required this.limitation,
  });

  final String summary;
  final String problem;
  final String method;
  final String result;
  final String limitation;

  factory Summary.fromJson(Map<String, dynamic> json) {
    return Summary(
      summary: json['summary'] as String? ?? '',
      problem: json['problem'] as String? ?? '',
      method: json['method'] as String? ?? '',
      result: json['result'] as String? ?? '',
      limitation: json['limitation'] as String? ?? '',
    );
  }
}
