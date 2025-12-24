class AdzunaJob {
  final String title;
  final String company;
  final String location;
  final String description;
  final String redirectUrl;

  AdzunaJob({
    required this.title,
    required this.company,
    required this.location,
    required this.description,
    required this.redirectUrl,
  });

  factory AdzunaJob.fromJson(Map<String, dynamic> json) {
    return AdzunaJob(
      title: json['title'] ?? '',
      company: json['company']?['display_name'] ?? '',
      location: json['location']?['display_name'] ?? '',
      description: json['description'] ?? '',
      redirectUrl: json['redirect_url'] ?? '',
    );
  }
}
