/// VPA validation request
class VpaValidationRequest {
  final String vpa;

  const VpaValidationRequest({required this.vpa});

  Map<String, dynamic> toJson() => {'vpa': vpa};
}
